# =============================================================================
# Task C5 — Scheduled capacity plus target tracking
# What this task does:
# Runs the Rahbar stack on an Auto Scaling group with CPU target tracking, plus two scheduled actions:
# pre-scale to 5 instances at 08:00 and back to 2 at 18:00 on weekdays.
# Status: not applied yet. Uses modules/rahbar-platform.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_vpc" "shared" {
  filter {
    name   = "tag:Name"
    values = ["N2-mumbai-dev"]
  }
}

module "platform" {
  providers = {
    aws        = aws
    aws.global = aws.global
  }
  source                  = "../../modules/rahbar-platform"
  shared_vpc_id           = data.aws_vpc.shared.id
  shared_subnet_base_cidr = "10.0.128.0/20"
  name                    = "bootcamp-c5"
  project                 = var.project
  owner                   = var.owner
  environment             = var.environment
  enable_database         = false
  db_password             = null
  stable_desired          = 1
  canary_desired          = 0
  canary_weight           = 0
  instance_type           = "t3.micro"
}

resource "aws_autoscaling_schedule" "campaign_start" {
  scheduled_action_name  = "c5-campaign-pre-scale"
  autoscaling_group_name = module.platform.stable_asg_name
  recurrence             = "0 8 * * MON-FRI"
  min_size               = 2
  max_size               = 6
  desired_capacity       = 5
}
resource "aws_autoscaling_schedule" "campaign_end" {
  scheduled_action_name  = "c5-campaign-return-to-baseline"
  autoscaling_group_name = module.platform.stable_asg_name
  recurrence             = "0 18 * * MON-FRI"
  min_size               = 2
  max_size               = 6
  desired_capacity       = 2
}
