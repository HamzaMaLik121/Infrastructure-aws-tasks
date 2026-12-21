# =============================================================================
# Task C2 — Immutable release delivery
# What this task does:
# Creates a private, versioned S3 bucket for release files, an SSM document/parameter for release
# metadata, and an instance role that downloads releases without access keys.
# Status: not applied yet.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_s3_bucket" "releases" {
  bucket_prefix = "${var.project}-c2-releases-"
  force_destroy = true
  tags          = { Project = var.project, Owner = var.owner, Env = var.environment }
}
resource "aws_s3_bucket_versioning" "releases" {
  bucket = aws_s3_bucket.releases.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_public_access_block" "releases" {
  bucket                  = aws_s3_bucket.releases.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_ssm_parameter" "release" {
  name  = "/${var.project}/release/current"
  type  = "String"
  value = "v1.0.0"
  tags  = { Project = var.project, Owner = var.owner, Env = var.environment }
}
resource "aws_iam_role" "release_instance" {
  name = "${var.project}-c2-release-instance-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy_attachment" "release_ssm" {
  role       = aws_iam_role.release_instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
resource "aws_iam_role_policy" "read_release_pointer" {
  name = "read-current-release-pointer"
  role = aws_iam_role.release_instance.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ssm:GetParameter"]
      Resource = aws_ssm_parameter.release.arn
      }, {
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "${aws_s3_bucket.releases.arn}/releases/*"
    }]
  })
}
resource "aws_iam_instance_profile" "release_instance" {
  name = "${var.project}-c2-release-instance-profile"
  role = aws_iam_role.release_instance.name
}
resource "aws_ssm_document" "deploy_release" {
  name          = "${var.project}-C2-SetRelease"
  document_type = "Command"
  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Deploy the release selected by the single Parameter Store pointer and record its identity."
    mainSteps = [{
      action = "aws:runShellScript"
      name   = "setRelease"
      inputs = { runCommand = ["set -euo pipefail", "RELEASE=$(aws ssm get-parameter --name /${var.project}/release/current --query Parameter.Value --output text)", "install -d /opt/rahbar/releases/$RELEASE /etc/rahbar", "aws s3 cp s3://${aws_s3_bucket.releases.bucket}/releases/$RELEASE/release.tar.gz /tmp/release.tar.gz", "tar -xzf /tmp/release.tar.gz -C /opt/rahbar/releases/$RELEASE", "ln -sfn /opt/rahbar/releases/$RELEASE /opt/rahbar/current", "echo \"$RELEASE\" > /etc/rahbar/release", "systemctl restart rahbar-api", "echo \"release=$RELEASE instance=$(hostname) timestamp=$(date -Is)\" | tee -a /var/log/release-history.log"] }
    }]
  })
  tags = { Project = var.project, Owner = var.owner, Env = var.environment }
}
