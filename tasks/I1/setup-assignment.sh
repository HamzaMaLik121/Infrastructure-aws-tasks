#!/bin/bash
set -e
terraform import aws_iam_user.assignment assignment
terraform import aws_iam_user_policy_attachment.assignment_admin 'assignment/arn:aws:iam::aws:policy/AdministratorAccess'
terraform apply
