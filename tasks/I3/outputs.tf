output "bucket_name" {
  value = aws_s3_bucket.workloads.bucket
}

output "workload_roles" {
  value = {
    for name, role in aws_iam_role.workload :
    name => role.arn
  }
}

output "instance_profiles" {
  value = {
    for name, profile in aws_iam_instance_profile.workload :
    name => profile.name
  }
}

output "ec2_instances" {
  value = {
    for name, instance in aws_instance.workload :
    name => {
      id         = instance.id
      private_ip = instance.private_ip
      type       = instance.instance_type
      profile    = instance.iam_instance_profile
    }
  }
}
