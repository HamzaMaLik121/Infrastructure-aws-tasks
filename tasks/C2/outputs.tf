output "release_bucket" { value = aws_s3_bucket.releases.bucket }
output "release_parameter" { value = aws_ssm_parameter.release.name }
output "deployment_document" { value = aws_ssm_document.deploy_release.name }

output "release_instance_profile" { value = aws_iam_instance_profile.release_instance.name }
output "release_instance_role" { value = aws_iam_role.release_instance.arn }
