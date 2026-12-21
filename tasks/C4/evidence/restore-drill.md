# C4 restore drill procedure

1. Write a unique marker file to a Project-tagged test EBS volume and record its SHA-256.
2. Wait for the AWS Backup recovery point from the daily/weekly plan.
3. Restore to a new volume in a different AZ in `ap-south-1`; attach to a temporary test instance and verify the marker/hash.
4. Restore the copied recovery point in `ap-southeast-1`; verify the same marker/hash.
5. Delete a disposable recovery point, then follow AWS Backup vault recovery workflow available for the account/region and record whether the point can be recovered. Do not assume deletion recovery without a successful test.
6. Time from restore request to attached/readable volume. Record against the four-hour RTO.
7. Delete temporary instances/volumes and retain only evidence screenshots/outputs.

Terraform provisions the plan and copy action; it does not fabricate restore results or automatically create a test instance.
