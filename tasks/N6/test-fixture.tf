data "aws_vpc" "dev" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name_tag]
  }
}
data "aws_route_table" "public" {
  vpc_id = data.aws_vpc.dev.id
  filter {
    name   = "tag:Name"
    values = ["N2-public-rt"]
  }
}
data "aws_availability_zones" "available" {
  state = "available"
}
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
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
resource "aws_subnet" "test_outside_public_tier" {
  vpc_id                  = data.aws_vpc.dev.id
  cidr_block              = var.test_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags = merge(local.common_tags, {
    Name = "N6-public-bpa-test-subnet"
    Tier = "test-not-public-tier"
  })
}
resource "aws_route_table_association" "test" {
  subnet_id      = aws_subnet.test_outside_public_tier.id
  route_table_id = data.aws_route_table.public.id
}
resource "aws_security_group" "test_open" {
  name        = "N6-deliberately-open-test-sg"
  description = "Temporary test fixture; VPC BPA must block internet ingress."
  vpc_id      = data.aws_vpc.dev.id
  ingress {
    description = "Deliberately open HTTP test port"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, { Name = "N6-deliberately-open-test-sg" })
}
resource "aws_instance" "test" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.test_outside_public_tier.id
  vpc_security_group_ids      = [aws_security_group.test_open.id]
  associate_public_ip_address = true
  user_data                   = <<-USERDATA
    #!/bin/bash
    dnf install -y python3
    mkdir -p /var/www/html
    echo "N6 BPA test endpoint" > /var/www/html/index.html
    cd /var/www/html
    nohup python3 -m http.server 8080 --bind 0.0.0.0 >/var/log/n6-http.log 2>&1 &
  USERDATA
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }
  root_block_device {
    encrypted             = true
    volume_type           = "gp3"
    delete_on_termination = true
  }
  tags = merge(local.common_tags, { Name = "N6-public-bpa-test-instance" })
}
