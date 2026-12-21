# C8 evidence

The implementation uses ALB TLS 1.2+ security policy, HTTP redirect when a certificate ARN is supplied, Global Accelerator static IPv4s, 90/10 stable/canary weighting, 30-second deregistration delay, and API logging of `X-Forwarded-For`.

Set `certificate_arn` to a validated ACM certificate in `ap-south-1` before applying. Without it, HTTPS and redirect are deliberately disabled; do not mark those acceptance criteria passed. Capture `test-ingress.sh`, Global Accelerator IP addresses, 200-client version distribution and scale-in drain evidence.
