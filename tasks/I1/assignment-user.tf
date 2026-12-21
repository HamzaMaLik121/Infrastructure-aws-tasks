locals {
  assignment_pgp_key_path = "${path.module}/assignment-public-key.asc"

  assignment_pgp_key_content = fileexists(local.assignment_pgp_key_path) ? trimspace(file(local.assignment_pgp_key_path)) : ""
}

resource "aws_iam_user" "assignment" {
  name = "assignment"
  path = "/"

  lifecycle {
    prevent_destroy = true
  }
}

# Admin access for the CTO comes from I2-CTO-Admins group, not a direct user policy.
# The direct AdministratorAccess attachment is deliberately not managed here.

resource "aws_iam_user_login_profile" "assignment" {
  user = aws_iam_user.assignment.name

  # Only read the PGP file when a non-empty key exists.
  # The I1 build script prevents creation without a valid key.
  pgp_key = local.assignment_pgp_key_content != "" ? filebase64(local.assignment_pgp_key_path) : null

  password_reset_required = true
}

output "assignment_encrypted_password" {
  value     = aws_iam_user_login_profile.assignment.encrypted_password
  sensitive = true
}
