# N5 — Design record: Admin access to private servers

## Problem
Engineers need shell access to app instances in private subnets, and developers need laptop-to-PostgreSQL debugging. No admin port may be open to the internet, and every session must be attributable to a named person.

## Options considered

| Dimension | SSM Session Manager | Bastion host + SSH |
|---|---|---|
| Open ports | No inbound admin port; agent initiates outbound HTTPS | Bastion requires inbound SSH or a managed access path |
| Credentials | IAM identity + short-lived SSM session; no SSH key distribution | SSH keys/certificates and bastion access lifecycle |
| Audit trail | CloudTrail records named StartSession API caller and time; session content logging can be enabled separately | SSH auth logs; central command recording needs extra tooling |
| Cost | SSM has no per-session charge; CloudWatch/S3 logging and NAT traffic can cost | Bastion EC2/EBS, patching, monitoring and public IPv4 |
| Leaver | Remove user from one IAM group / permission set | Remove SSH keys from bastion and every host, plus IAM access |
| Operations | SSM agent, instance role and outbound HTTPS required | Patch/scale bastion, harden SSH and manage keys |

## Chosen design
Use Systems Manager Session Manager. Attach `N5-SSM-ManagedInstanceProfile` to each app instance; named developers join `N5-SSM-Operators`. Use `AWS-StartPortForwardingSessionToRemoteHost` to forward a laptop's local port to PostgreSQL through an SSM-managed app instance. The database has no public route or public ingress.

## What I give up
The app instances need outbound HTTPS to Systems Manager (through N3 NAT in this assignment). CloudTrail records who opened a session and when; it does not automatically record every command typed. Enable Session Manager session content logging separately if command-level recording is required.

## Validation
Use `lookup-sessions.sh` to capture CloudTrail StartSession events. Remove one developer from `N5-SSM-Operators` and prove the next StartSession is denied.

The operator policy scopes `ssm:StartSession` to EC2 instances tagged `Project=bootcamp` and `Role=app`. The C1 app instance must carry these tags. Do not tag database instances as `Role=app`.
