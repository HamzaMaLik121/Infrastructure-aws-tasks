# =============================================================================
# Task C3 — PostgreSQL EBS performance test
# What this task does:
# Creates an EC2 host with two gp3 volumes (baseline vs high IOPS), attaches both, and runs the disk
# benchmark to compare throughput and latency.
# Status: not applied yet. Needs benchmark_subnet_id (a subnet in the target AZ).
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_availability_zones" "available" { state = "available" }
resource "aws_ebs_volume" "benchmark" {
  availability_zone = var.benchmark_subnet_id == null ? data.aws_availability_zones.available.names[0] : data.aws_subnet.benchmark[0].availability_zone
  size              = 100
  type              = "gp3"
  iops              = 12000
  throughput        = 500
  encrypted         = true
  tags              = { Name = "C3-gp3-benchmark", Project = var.project, Owner = var.owner, Env = var.environment }
}
resource "aws_ebs_volume" "baseline" {
  availability_zone = var.benchmark_subnet_id == null ? data.aws_availability_zones.available.names[0] : data.aws_subnet.benchmark[0].availability_zone
  size              = 100
  type              = "gp3"
  iops              = 3000
  throughput        = 125
  encrypted         = true
  tags              = { Name = "C3-gp3-baseline", Project = var.project, Owner = var.owner, Env = var.environment }
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}
resource "aws_security_group" "benchmark" {
  count       = var.benchmark_subnet_id == null ? 0 : 1
  name_prefix = "${var.project}-c3-benchmark-"
  description = "No inbound access; temporary EBS benchmark host"
  vpc_id      = data.aws_subnet.benchmark[0].vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Project = var.project, Owner = var.owner, Env = var.environment }
}
data "aws_subnet" "benchmark" {
  count = var.benchmark_subnet_id == null ? 0 : 1
  id    = var.benchmark_subnet_id
}
resource "aws_instance" "benchmark" {
  count                       = var.benchmark_subnet_id == null ? 0 : 1
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.benchmark_instance_type
  subnet_id                   = var.benchmark_subnet_id
  vpc_security_group_ids      = [aws_security_group.benchmark[0].id]
  iam_instance_profile        = aws_iam_instance_profile.benchmark[0].name
  associate_public_ip_address = true
  user_data                   = <<-USERDATA
    #!/bin/bash
    dnf install -y fio
    cat >/usr/local/bin/run-ebs-benchmark <<'SCRIPT'
    #!/bin/bash
    set -euo pipefail
    for device in /dev/nvme1n1 /dev/nvme2n1; do
      [[ -b "$device" ]] || continue
      fio --name=randread --filename="$device" --direct=1 --rw=randread --bs=4k --iodepth=32 --numjobs=4 --runtime=300 --time_based --group_reporting --output="/tmp/$(basename "$device")-fio.txt"
    done
    SCRIPT
    chmod +x /usr/local/bin/run-ebs-benchmark
  USERDATA
  root_block_device {
    encrypted             = true
    volume_type           = "gp3"
    volume_size           = 20
    delete_on_termination = true
  }
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }
  tags       = { Name = "C3-fio-benchmark", Project = var.project, Owner = var.owner, Env = var.environment }
  depends_on = [aws_iam_role_policy_attachment.benchmark_ssm]
}
resource "aws_volume_attachment" "baseline" {
  count       = var.benchmark_subnet_id == null ? 0 : 1
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.baseline.id
  instance_id = aws_instance.benchmark[0].id
}
resource "aws_volume_attachment" "benchmark" {
  count       = var.benchmark_subnet_id == null ? 0 : 1
  device_name = "/dev/sdg"
  volume_id   = aws_ebs_volume.benchmark.id
  instance_id = aws_instance.benchmark[0].id
}
resource "aws_iam_role" "benchmark" {
  count       = var.benchmark_subnet_id == null ? 0 : 1
  name_prefix = "${var.project}-c3-ssm-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy_attachment" "benchmark_ssm" {
  count      = var.benchmark_subnet_id == null ? 0 : 1
  role       = aws_iam_role.benchmark[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
resource "aws_iam_instance_profile" "benchmark" {
  count       = var.benchmark_subnet_id == null ? 0 : 1
  name_prefix = "${var.project}-c3-profile-"
  role        = aws_iam_role.benchmark[0].name
}
