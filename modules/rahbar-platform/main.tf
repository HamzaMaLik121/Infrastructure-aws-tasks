data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_region" "current" {}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  azs                   = slice(data.aws_availability_zones.available.names, 0, 3)
  common_tags           = { Project = var.project, Owner = var.owner, Env = var.environment }
  shared                = var.shared_vpc_id != null
  vpc_id                = local.shared ? var.shared_vpc_id : one(aws_vpc.this[*].id)
  network_cidr          = local.shared ? "10.0.0.0/16" : var.vpc_cidr
  public_cidrs          = local.shared ? [for i in range(3) : cidrsubnet(var.shared_subnet_base_cidr, 4, i)] : [for i in range(3) : cidrsubnet(var.vpc_cidr, 8, i)]
  app_cidrs             = local.shared ? [for i in range(3) : cidrsubnet(var.shared_subnet_base_cidr, 4, i + 4)] : [for i in range(3) : cidrsubnet(var.vpc_cidr, 4, i + 1)]
  db_cidrs              = local.shared ? [for i in range(3) : cidrsubnet(var.shared_subnet_base_cidr, 4, i + 10)] : [for i in range(3) : cidrsubnet(var.vpc_cidr, 8, i + 10)]
  app_script_path       = "${path.module}/../../capstone/rahbar-api/server.py"
  rollback_listener_arn = var.certificate_arn == null ? aws_lb_listener.http.arn : aws_lb_listener.https[0].arn
  user_data             = <<-USERDATA
    #!/bin/bash
    set -euxo pipefail
    umask 077
    dnf install -y python3 python3-pip awscli || true
    install -d -m 0755 /opt/rahbar /var/log /etc/rahbar
    %{if var.enable_database}
    pip3 install 'psycopg[binary]'
    aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.db[0].arn} --query SecretString --output text > /etc/rahbar-db-secret.json
    python3 -c 'import json; s=json.load(open("/etc/rahbar-db-secret.json")); f=open("/etc/rahbar/db.env","w"); f.write("DB_HOST="+json.dumps(s["host"])+"\nDB_PORT=5432\nDB_NAME="+json.dumps(s["dbname"])+"\nDB_USER="+json.dumps(s["username"])+"\nDB_PASSWORD="+json.dumps(s["password"])+"\n"); f.close()'
    chmod 600 /etc/rahbar/db.env
    rm -f /etc/rahbar-db-secret.json
    %{endif}
    for i in $(seq 1 30); do
      aws s3 cp s3://${aws_s3_bucket.logs.id}/app/server.py /opt/rahbar/server.py --only-show-errors && break
      sleep 2
    done
    test -s /opt/rahbar/server.py
    cat > /etc/systemd/system/rahbar-api.service <<'UNIT'
    [Unit]
    Description=Rahbar Tracking API
    After=network-online.target
    [Service]
    Type=simple
    Environment=APP_VERSION=APP_RELEASE
    Environment=APP_BAD_RELEASE=APP_BAD_RELEASE
    Environment=PORT=8080
    Environment=LOG_FILE=/var/log/rahbar-api.log
    %{if var.enable_database}
    EnvironmentFile=/etc/rahbar/db.env
    Environment=PHOTO_BUCKET=${aws_s3_bucket.photos[0].bucket}
    %{endif}
    ExecStart=/usr/bin/python3 /opt/rahbar/server.py
    Restart=always
    RestartSec=2
    User=root
    KillSignal=SIGTERM
    TimeoutStopSec=35
    [Install]
    WantedBy=multi-user.target
    UNIT
    systemctl daemon-reload
    systemctl enable --now rahbar-api
    cat > /etc/systemd/system/rahbar-log-upload.service <<'UPLOAD'
    [Unit]
    Description=Upload Rahbar logs before shutdown
    DefaultDependencies=no
    Before=shutdown.target
    [Service]
    Type=oneshot
    ExecStart=/bin/bash -c 'aws s3 cp /var/log/rahbar-api.log s3://${aws_s3_bucket.logs.id}/instances/$(hostname)-$(date +%s).log || true'
    [Install]
    WantedBy=shutdown.target
    UPLOAD
    systemctl enable rahbar-log-upload.service
  USERDATA
}

data "aws_route_tables" "shared_public" {
  count = local.shared ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [var.shared_vpc_id]
  }
  filter {
    name   = "tag:Name"
    values = ["N2-public-rt"]
  }
}

data "aws_route_tables" "shared_app" {
  count = local.shared ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [var.shared_vpc_id]
  }
  filter {
    name   = "tag:Tier"
    values = ["app"]
  }
}

resource "aws_vpc" "this" {
  count                = local.shared ? 0 : 1
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = merge(local.common_tags, { Name = "${var.name}-vpc" })
}

resource "aws_internet_gateway" "this" {
  count  = local.shared ? 0 : 1
  vpc_id = local.vpc_id
  tags   = merge(local.common_tags, { Name = "${var.name}-igw" })
}

resource "aws_subnet" "public" {
  count                   = 3
  vpc_id                  = local.vpc_id
  availability_zone       = local.azs[count.index]
  cidr_block              = local.public_cidrs[count.index]
  map_public_ip_on_launch = false
  tags = merge(local.common_tags, {
    Name = "${var.name}-public-${count.index + 1}"
    Tier = "public"
  })
}

resource "aws_route_table" "public" {
  count  = local.shared ? 0 : 1
  vpc_id = local.vpc_id
  tags   = merge(local.common_tags, { Name = "${var.name}-public-rt" })
}

resource "aws_route" "public_default" {
  count                  = local.shared ? 0 : 1
  route_table_id         = aws_route_table.public[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this[0].id
}

resource "aws_route_table_association" "public" {
  count          = 3
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = local.shared ? data.aws_route_tables.shared_public[0].ids[0] : aws_route_table.public[0].id
}

# Private application tier: no public IPs; outbound internet only through NAT.
resource "aws_subnet" "app" {
  count                   = 3
  vpc_id                  = local.vpc_id
  availability_zone       = local.azs[count.index]
  cidr_block              = local.app_cidrs[count.index]
  map_public_ip_on_launch = false
  tags = merge(local.common_tags, {
    Name = "${var.name}-app-${count.index + 1}"
    Tier = "app"
  })
}

resource "aws_eip" "nat" {
  count  = local.shared ? 0 : 3
  domain = "vpc"
  tags   = merge(local.common_tags, { Name = "${var.name}-nat-eip-${count.index + 1}" })
}

resource "aws_nat_gateway" "this" {
  count         = local.shared ? 0 : 3
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags          = merge(local.common_tags, { Name = "${var.name}-nat-${count.index + 1}" })
}

resource "aws_route_table" "app" {
  count  = local.shared ? 0 : 3
  vpc_id = local.vpc_id
  tags   = merge(local.common_tags, { Name = "${var.name}-app-rt-${count.index + 1}", Tier = "app" })
}

resource "aws_route" "app_nat" {
  count                  = local.shared ? 0 : 3
  route_table_id         = aws_route_table.app[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[count.index].id
}

resource "aws_route_table_association" "app" {
  count          = 3
  subnet_id      = aws_subnet.app[count.index].id
  route_table_id = local.shared ? sort(data.aws_route_tables.shared_app[0].ids)[count.index] : aws_route_table.app[count.index].id
}

resource "aws_subnet" "database" {
  count                   = 3
  vpc_id                  = local.vpc_id
  availability_zone       = local.azs[count.index]
  cidr_block              = local.db_cidrs[count.index]
  map_public_ip_on_launch = false
  tags = merge(local.common_tags, {
    Name = "${var.name}-db-${count.index + 1}"
    Tier = "database"
  })
}

resource "aws_route_table" "database" {
  vpc_id = local.vpc_id
  tags   = merge(local.common_tags, { Name = "${var.name}-database-isolated-rt" })
}

resource "aws_route_table_association" "database" {
  count          = 3
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}

resource "aws_security_group" "alb" {
  name        = "${var.name}-alb-sg"
  description = "Public HTTP and HTTPS entry point"
  vpc_id      = local.vpc_id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [local.network_cidr]
  }
  tags = merge(local.common_tags, { Name = "${var.name}-alb-sg" })
}

resource "aws_security_group" "app" {
  name        = "${var.name}-app-sg"
  description = "App accepts traffic only from the ALB"
  vpc_id      = local.vpc_id
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, { Name = "${var.name}-app-sg" })
}

resource "aws_security_group" "database" {
  count       = var.enable_database ? 1 : 0
  name        = "${var.name}-db-sg"
  description = "PostgreSQL reachable only from app instances"
  vpc_id      = local.vpc_id
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [local.network_cidr]
  }
  tags = merge(local.common_tags, { Name = "${var.name}-db-sg" })
}

resource "aws_s3_object" "app" {
  bucket       = aws_s3_bucket.logs.id
  key          = "app/server.py"
  source       = local.app_script_path
  etag         = filemd5(local.app_script_path)
  content_type = "text/x-python"
  tags         = local.common_tags
}

resource "aws_s3_bucket" "logs" {
  bucket_prefix = "${var.name}-logs-"
  force_destroy = true
  tags          = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    id     = "expire-lab-logs"
    status = "Enabled"
    expiration {
      days = var.log_retention_days
    }
  }
}

resource "aws_iam_role" "instance" {
  name_prefix = "${var.name}-ec2-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "logs" {
  name = "upload-rahbar-logs-and-db-secret"
  role = aws_iam_role.instance.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([{
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "${aws_s3_bucket.logs.arn}/app/*"
      }, {
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = "${aws_s3_bucket.logs.arn}/instances/*"
      }], var.enable_database ? [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = "${aws_s3_bucket.photos[0].arn}/*"
      }, {
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = aws_secretsmanager_secret.db[0].arn
    }] : [])
  })
}

resource "aws_iam_instance_profile" "this" {
  name_prefix = "${var.name}-profile-"
  role        = aws_iam_role.instance.name
}

resource "aws_lb" "this" {
  name                       = substr(replace("${var.name}-alb", "_", "-"), 0, 32)
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = aws_subnet.public[*].id
  enable_deletion_protection = false
  tags                       = local.common_tags
}

resource "aws_lb_target_group" "stable" {
  name                 = substr("${var.name}-stable", 0, 32)
  port                 = 8080
  protocol             = "HTTP"
  vpc_id               = local.vpc_id
  deregistration_delay = 30
  health_check {
    path                = "/health"
    matcher             = "200"
    interval            = 15
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
  tags = merge(local.common_tags, { ReleaseTrack = "stable" })
}

resource "aws_lb_target_group" "canary" {
  name                 = substr("${var.name}-canary", 0, 32)
  port                 = 8080
  protocol             = "HTTP"
  vpc_id               = local.vpc_id
  deregistration_delay = 30
  health_check {
    path                = "/health"
    matcher             = "200"
    interval            = 15
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
  tags = merge(local.common_tags, { ReleaseTrack = "canary" })
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type = var.certificate_arn == null ? "forward" : "redirect"
    dynamic "forward" {
      for_each = var.certificate_arn == null ? [1] : []
      content {
        target_group {
          arn    = aws_lb_target_group.stable.arn
          weight = 100 - var.canary_weight
        }
        target_group {
          arn    = aws_lb_target_group.canary.arn
          weight = var.canary_weight
        }
      }
    }
    dynamic "redirect" {
      for_each = var.certificate_arn == null ? [] : [1]
      content {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
}

resource "aws_lb_listener" "https" {
  count             = var.certificate_arn == null ? 0 : 1
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn
  default_action {
    type = "forward"
    forward {
      stickiness {
        enabled  = false
        duration = 1
      }
      target_group {
        arn    = aws_lb_target_group.stable.arn
        weight = 100 - var.canary_weight
      }
      target_group {
        arn    = aws_lb_target_group.canary.arn
        weight = var.canary_weight
      }
    }
  }
}

resource "aws_launch_template" "stable" {
  name_prefix   = "${var.name}-stable-"
  image_id      = data.aws_ami.al2023.id
  instance_type = var.instance_type
  network_interfaces {
    device_index                = 0
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app.id]
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.this.name
  }
  user_data = base64encode(replace(replace(local.user_data, "APP_RELEASE", "v1-stable"), "APP_BAD_RELEASE", "false"))
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      encrypted             = true
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }
  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.common_tags, { Name = "${var.name}-stable", Release = "v1-stable" })
  }
  update_default_version = true
  depends_on             = [aws_iam_role_policy.logs, aws_s3_object.app, aws_secretsmanager_secret_version.db]
}

resource "aws_launch_template" "canary" {
  name_prefix   = "${var.name}-canary-"
  image_id      = data.aws_ami.al2023.id
  instance_type = var.instance_type
  network_interfaces {
    device_index                = 0
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app.id]
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.this.name
  }
  user_data = base64encode(replace(replace(local.user_data, "APP_RELEASE", "v2-canary"), "APP_BAD_RELEASE", tostring(var.simulate_bad_canary)))
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      encrypted             = true
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }
  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.common_tags, { Name = "${var.name}-canary", Release = "v2-canary" })
  }
  update_default_version = true
  depends_on             = [aws_iam_role_policy.logs, aws_s3_object.app, aws_secretsmanager_secret_version.db]
}

resource "aws_autoscaling_group" "stable" {
  name                      = "${var.name}-stable-asg"
  min_size                  = min(2, var.stable_desired)
  desired_capacity          = var.stable_desired
  max_size                  = 6
  vpc_zone_identifier       = aws_subnet.app[*].id
  target_group_arns         = [aws_lb_target_group.stable.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 180
  launch_template {
    id      = aws_launch_template.stable.id
    version = "$Latest"
  }
  termination_policies = ["OldestLaunchTemplate", "Default"]
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 90
      instance_warmup        = 180
    }
  }
  tag {
    key                 = "Project"
    value               = var.project
    propagate_at_launch = true
  }
  tag {
    key                 = "Owner"
    value               = var.owner
    propagate_at_launch = true
  }
  tag {
    key                 = "Env"
    value               = var.environment
    propagate_at_launch = true
  }
  tag {
    key                 = "Release"
    value               = "v1-stable"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_group" "canary" {
  name                      = "${var.name}-canary-asg"
  min_size                  = min(1, var.canary_desired)
  desired_capacity          = var.canary_desired
  max_size                  = 3
  vpc_zone_identifier       = aws_subnet.app[*].id
  target_group_arns         = [aws_lb_target_group.canary.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 180
  launch_template {
    id      = aws_launch_template.canary.id
    version = "$Latest"
  }
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 90
      instance_warmup        = 180
    }
  }
  tag {
    key                 = "Project"
    value               = var.project
    propagate_at_launch = true
  }
  tag {
    key                 = "Owner"
    value               = var.owner
    propagate_at_launch = true
  }
  tag {
    key                 = "Env"
    value               = var.environment
    propagate_at_launch = true
  }
  tag {
    key                 = "Release"
    value               = "v2-canary"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_policy" "stable_cpu" {
  name                   = "${var.name}-stable-cpu-target"
  autoscaling_group_name = aws_autoscaling_group.stable.name
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}

resource "aws_autoscaling_lifecycle_hook" "termination" {
  name                   = "${var.name}-termination-drain"
  autoscaling_group_name = aws_autoscaling_group.stable.name
  lifecycle_transition   = "autoscaling:EC2_INSTANCE_TERMINATING"
  heartbeat_timeout      = 120
  default_result         = "CONTINUE"
}

resource "aws_db_subnet_group" "this" {
  count       = var.enable_database ? 1 : 0
  name_prefix = "${var.name}-db-"
  subnet_ids  = aws_subnet.database[*].id
  tags        = local.common_tags
}

resource "aws_db_instance" "this" {
  count                      = var.enable_database ? 1 : 0
  identifier_prefix          = "${var.name}-pg-"
  engine                     = "postgres"
  engine_version             = "16.16"
  instance_class             = var.db_instance_class
  allocated_storage          = 20
  max_allocated_storage      = 100
  storage_type               = "gp3"
  storage_encrypted          = true
  db_name                    = var.db_name
  username                   = var.db_username
  password                   = var.db_password
  port                       = 5432
  db_subnet_group_name       = aws_db_subnet_group.this[0].name
  vpc_security_group_ids     = [aws_security_group.database[0].id]
  publicly_accessible        = false
  multi_az                   = true
  backup_retention_period    = 1
  deletion_protection        = false
  skip_final_snapshot        = true
  auto_minor_version_upgrade = true
  tags                       = merge(local.common_tags, { BackupPlan = "C4" })
}

resource "aws_globalaccelerator_accelerator" "this" {
  provider        = aws.global
  count           = var.enable_global_accelerator ? 1 : 0
  name            = "${var.name}-static-ingress"
  enabled         = true
  ip_address_type = "IPV4"
  attributes {
    flow_logs_enabled = false
  }
  tags = local.common_tags
}

resource "aws_globalaccelerator_listener" "https" {
  provider        = aws.global
  count           = var.enable_global_accelerator ? 1 : 0
  accelerator_arn = aws_globalaccelerator_accelerator.this[0].id
  client_affinity = "NONE"
  protocol        = "TCP"
  port_range {
    from_port = 80
    to_port   = 80
  }
  port_range {
    from_port = 443
    to_port   = 443
  }
}

resource "aws_globalaccelerator_endpoint_group" "alb" {
  provider              = aws.global
  count                 = var.enable_global_accelerator ? 1 : 0
  listener_arn          = aws_globalaccelerator_listener.https[0].id
  endpoint_group_region = data.aws_region.current.region
  endpoint_configuration {
    endpoint_id = aws_lb.this.arn
    weight      = 128
  }
  health_check_protocol = "HTTP"
  health_check_port     = 80
  health_check_path     = "/health"
}


resource "aws_s3_bucket" "photos" {
  count         = var.enable_database ? 1 : 0
  bucket_prefix = "${var.name}-delivery-photos-"
  force_destroy = true
  tags          = merge(local.common_tags, { DataClass = "delivery-photos" })
}

resource "aws_s3_bucket_public_access_block" "photos" {
  count                   = var.enable_database ? 1 : 0
  bucket                  = aws_s3_bucket.photos[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "photos" {
  count  = var.enable_database ? 1 : 0
  bucket = aws_s3_bucket.photos[0].id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "photos" {
  count  = var.enable_database ? 1 : 0
  bucket = aws_s3_bucket.photos[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_secretsmanager_secret" "db" {
  count                   = var.enable_database ? 1 : 0
  name_prefix             = "${var.name}-postgres-credentials-"
  recovery_window_in_days = 0
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "db" {
  count     = var.enable_database ? 1 : 0
  secret_id = aws_secretsmanager_secret.db[0].id
  secret_string = jsonencode({
    host     = aws_db_instance.this[0].address
    dbname   = var.db_name
    username = var.db_username
    password = var.db_password
  })
}

resource "aws_iam_role" "rollback_lambda" {
  count       = var.enable_auto_rollback ? 1 : 0
  name_prefix = "${var.name}-rollback-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "rollback_logs" {
  count      = var.enable_auto_rollback ? 1 : 0
  role       = aws_iam_role.rollback_lambda[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "rollback_listener" {
  count = var.enable_auto_rollback ? 1 : 0
  name  = "rollback-canary-listener"
  role  = aws_iam_role.rollback_lambda[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["elasticloadbalancing:ModifyListener", "elasticloadbalancing:DescribeListeners"]
      Resource = local.rollback_listener_arn
    }]
  })
}

resource "aws_lambda_function" "rollback" {
  count            = var.enable_auto_rollback ? 1 : 0
  function_name    = "${var.name}-canary-auto-rollback"
  role             = aws_iam_role.rollback_lambda[0].arn
  handler          = "lambda_function.handler"
  runtime          = "python3.12"
  filename         = "${path.module}/../../capstone/rollback/rollback.zip"
  source_code_hash = filebase64sha256("${path.module}/../../capstone/rollback/rollback.zip")
  timeout          = 30
  environment {
    variables = {
      LISTENER_ARN            = local.rollback_listener_arn
      STABLE_TARGET_GROUP_ARN = aws_lb_target_group.stable.arn
    }
  }
  depends_on = [aws_iam_role_policy_attachment.rollback_logs, aws_iam_role_policy.rollback_listener]
  tags       = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "canary_5xx" {
  count               = var.enable_auto_rollback ? 1 : 0
  alarm_name          = "${var.name}-canary-target-5xx"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  treat_missing_data  = "notBreaching"
  dimensions = {
    LoadBalancer = aws_lb.this.arn_suffix
    TargetGroup  = aws_lb_target_group.canary.arn_suffix
  }
  tags = local.common_tags
}

resource "aws_cloudwatch_event_rule" "rollback_alarm" {
  count = var.enable_auto_rollback ? 1 : 0
  name  = "${var.name}-rollback-on-canary-5xx"
  event_pattern = jsonencode({
    source        = ["aws.cloudwatch"]
    "detail-type" = ["CloudWatch Alarm State Change"]
    detail = {
      alarmName = [aws_cloudwatch_metric_alarm.canary_5xx[0].alarm_name]
      state     = { value = ["ALARM"] }
    }
  })
  tags = local.common_tags
}

resource "aws_cloudwatch_event_target" "rollback_lambda" {
  count     = var.enable_auto_rollback ? 1 : 0
  rule      = aws_cloudwatch_event_rule.rollback_alarm[0].name
  target_id = "rollback-canary"
  arn       = aws_lambda_function.rollback[0].arn
}

resource "aws_lambda_permission" "allow_events" {
  count         = var.enable_auto_rollback ? 1 : 0
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.rollback[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.rollback_alarm[0].arn
}
