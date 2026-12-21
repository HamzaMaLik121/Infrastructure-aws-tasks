# =============================================================================
# Task I3 — Identities for workloads
# What this task does:
# Gives three EC2 workloads their own IAM role and S3 prefix. Adds a small private EC2 host, NAT and
# S3 bucket to prove the roles work through SSM temporary credentials until they expire.
# Status: not applied yet. Apply it, capture evidence, then tear it down (it has EC2 and NAT cost).
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

locals {
  bucket_name = "bootcamp-i3-workloads-${data.aws_caller_identity.current.account_id}-${var.aws_region}"
  bucket_arn  = "arn:aws:s3:::${local.bucket_name}"

  common_tags = {
    Project = var.project
    Owner   = var.owner
    Env     = var.env
    Task    = "I3"
  }

  workloads = {
    notes_api = {
      role_name    = "I3-notes-api"
      profile_name = "I3-notes-api"
      policy_name  = "I3-notes-api-s3"
      policy_file  = "policies/notes-api.json"
    }

    tasks_api = {
      role_name    = "I3-tasks-api"
      profile_name = "I3-tasks-api"
      policy_name  = "I3-tasks-api-s3"
      policy_file  = "policies/tasks-api.json"
    }

    nightly_reconciliation = {
      role_name    = "I3-nightly-reconciliation"
      profile_name = "I3-nightly-reconciliation"
      policy_name  = "I3-nightly-reconciliation-s3"
      policy_file  = "policies/nightly-reconciliation.json"
    }
  }
}

# Default VPC and subnet
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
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

# Shared S3 bucket
resource "aws_s3_bucket" "workloads" {
  bucket = local.bucket_name
  tags   = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "workloads" {
  bucket                  = aws_s3_bucket.workloads.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "workloads" {
  bucket = aws_s3_bucket.workloads.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "workloads" {
  bucket = aws_s3_bucket.workloads.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Workload IAM roles
resource "aws_iam_role" "workload" {
  for_each = local.workloads

  name = each.value.role_name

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

# Exact S3 permissions per workload
resource "aws_iam_policy" "workload_s3" {
  for_each = local.workloads

  name        = each.value.policy_name
  description = "I3 least-privilege S3 policy for ${each.key}"

  policy = replace(
    file("${path.module}/${each.value.policy_file}"),
    "@@BUCKET_ARN@@",
    local.bucket_arn
  )

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "workload_s3" {
  for_each = local.workloads

  role       = aws_iam_role.workload[each.key].name
  policy_arn = aws_iam_policy.workload_s3[each.key].arn
}

# Systems Manager access for administration and verification.
# This does not grant additional S3 permissions.
resource "aws_iam_role_policy_attachment" "ssm" {
  for_each = local.workloads

  role       = aws_iam_role.workload[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# EC2 instance profiles
resource "aws_iam_instance_profile" "workload" {
  for_each = local.workloads

  name = each.value.profile_name
  role = aws_iam_role.workload[each.key].name

  tags = local.common_tags
}

# No inbound access. Outbound access supports SSM and AWS services.
resource "aws_security_group" "workloads" {
  name        = "I3-workload-security-group"
  description = "No inbound access for I3 workload instances"
  vpc_id      = data.aws_vpc.default.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

# Three independent EC2 workload instances
resource "aws_instance" "workload" {
  for_each = local.workloads

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.i3_private.id
  vpc_security_group_ids = [aws_security_group.workloads.id]

  iam_instance_profile = aws_iam_instance_profile.workload[each.key].name

  associate_public_ip_address = false

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  user_data = <<-USERDATA
    #!/bin/bash
    set -e

    systemctl enable --now amazon-ssm-agent

    mkdir -p /var/log/i3

    for i in $(seq 1 30); do
      TOKEN=$(curl -fsS -X PUT \
        http://169.254.169.254/latest/api/token \
        -H "X-aws-ec2-metadata-token-ttl-seconds: 21600") || true

      if [ -n "$TOKEN" ]; then
        break
      fi
      sleep 5
    done

    ROLE=$(curl -fsS \
      -H "X-aws-ec2-metadata-token: $TOKEN" \
      http://169.254.169.254/latest/meta-data/iam/security-credentials/)

    EXPIRY=$(curl -fsS \
      -H "X-aws-ec2-metadata-token: $TOKEN" \
      "http://169.254.169.254/latest/meta-data/iam/security-credentials/$ROLE" \
      | python3 -c 'import json,sys; print(json.load(sys.stdin)["Expiration"])')

    {
      echo "Workload: ${each.key}"
      echo "IAM role: $ROLE"
      echo "Temporary credential expiration: $EXPIRY"
      echo "Credential source: EC2 IMDSv2"
    } > /var/log/i3/credential-expiry.txt

    chmod 600 /var/log/i3/credential-expiry.txt
    unset TOKEN
  USERDATA

  tags = merge(local.common_tags, {
    Name     = "I3-${each.key}"
    Workload = each.key
  })

  depends_on = [
    aws_iam_role_policy_attachment.workload_s3,
    aws_iam_role_policy_attachment.ssm
  ]
}

# I3 private networking: private workloads use a NAT Gateway for outbound access.
data "aws_subnets" "i3_public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "map-public-ip-on-launch"
    values = ["true"]
  }
}

data "aws_subnet" "i3_public" {
  id = data.aws_subnets.i3_public.ids[0]
}

resource "aws_subnet" "i3_private" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "172.31.240.0/24"
  availability_zone       = data.aws_subnet.i3_public.availability_zone
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, { Name = "I3-private-subnet" })
}

resource "aws_eip" "i3_nat" {
  domain = "vpc"

  tags = merge(local.common_tags, { Name = "I3-nat-eip" })
}

resource "aws_nat_gateway" "i3" {
  allocation_id = aws_eip.i3_nat.id
  subnet_id     = data.aws_subnet.i3_public.id

  depends_on = [aws_eip.i3_nat]

  tags = merge(local.common_tags, { Name = "I3-nat-gateway" })
}

resource "aws_route_table" "i3_private" {
  vpc_id = data.aws_vpc.default.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.i3.id
  }

  tags = merge(local.common_tags, { Name = "I3-private-route-table" })
}

resource "aws_route_table_association" "i3_private" {
  subnet_id      = aws_subnet.i3_private.id
  route_table_id = aws_route_table.i3_private.id
}
