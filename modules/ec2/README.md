# EC2 module

Creates one EC2 instance with IMDSv2 required, encrypted gp3 root volume, caller-supplied subnet/security groups and optional instance profile/user data.

Required inputs: `name`, `ami_id`, `subnet_id`, `security_group_ids`. Optional: `instance_type` (default `t3.micro`), `instance_profile_name`, `user_data`, `tags`.

Outputs: `instance_id` and `private_ip`.

This module does not open inbound ports. The caller must supply a least-privilege security group and an AMI compatible with the architecture/region.
