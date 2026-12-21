# N8 — Design record: The cost of IPv4

## Problem
Inventory public IPv4 addresses and give app tier outbound-only IPv6.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Dual-stack + egress-only IGW | Route IPv6 outbound through EIGW. | No unsolicited inbound sessions. | IPv4-only dependencies remain. |
| IPv4 NAT only | Keep all egress IPv4. | Compatible. | Address and NAT cost. |

## Chosen design
Associate IPv6 CIDR, assign app subnet /64s, route ::/0 via egress-only IGW, retain IPv4 NAT for IPv4-only services.

## What I give up
IPv6 does not replace IPv4 for older clients and IPv4-only APIs.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
