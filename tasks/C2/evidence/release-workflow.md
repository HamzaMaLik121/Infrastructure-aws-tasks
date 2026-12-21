# C2 release workflow

- Upload immutable artifact: `aws s3 cp release.tar.gz s3://BUCKET/releases/v1.0.0/release.tar.gz` (upload a versioned artifact at that immutable key).
- Record release pointer: `aws ssm put-parameter --name /bootcamp/release/current --type String --value v1.0.0 --overwrite`.
- Invoke the `bootcamp-C2-SetRelease` SSM document against a tagged managed instance; it reads the single Parameter Store pointer, downloads that versioned tarball, extracts it into a versioned release directory, switches the `current` symlink, restarts the service and records the release.
- Roll back by changing only the Parameter Store pointer to the previous retained object version, then re-run the same SSM document.
- Inventory: use `aws ssm describe-instance-information` plus `aws ssm list-command-invocations` and the instance `/etc/rahbar/release` file.

Capture boot-to-healthy timing before/after and the SSM command history. Do not mark the acceptance item complete from a successful Terraform plan alone.
