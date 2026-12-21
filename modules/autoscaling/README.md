# Auto Scaling module

Creates a launch template and Auto Scaling group across caller-supplied subnets. IMDSv2 is required and the root gp3 volume is encrypted. An instance profile is optional; target group ARNs enable ELB health checks.

Required inputs: `name`, `ami_id`, `subnet_ids`, `security_group_ids`. Optional capacity defaults: min 2, desired 2, max 6.

Outputs: ASG name and launch-template ID.

The caller is responsible for a valid AMI, subnet/AZ spread, capacity limits, alarms, scaling policies, lifecycle hooks and service-specific user data.
