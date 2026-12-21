# N5 evidence commands

1. Shell session: `aws ssm start-session --target INSTANCE_ID`.
2. DB port forward: `./port-forward-example.sh INSTANCE_ID PRIVATE_DB_HOST 15432 5432`; connect the local DB client to `127.0.0.1:15432`.
3. Verify no public admin ingress: `aws ec2 describe-security-groups --query 'SecurityGroups[].IpPermissions'`.
4. Named session audit: `./lookup-sessions.sh` and inspect `CloudTrailEvent.userIdentity` and `eventTime`.
5. Revoke one operator by removing them from `N5-SSM-Operators`, then prove `StartSession` is denied.

Record the named identity and timestamp, not credentials or session tokens.

The target instance must have `Project=bootcamp` and `Role=app` tags, and the N5 instance profile. The N5 policy intentionally denies sessions to untagged/non-app instances.
