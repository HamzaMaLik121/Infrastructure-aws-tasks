# N1 — Design record: An address plan for the next five years

## Problem

Reserve non-overlapping IPv4 ranges for dev, staging and production in Mumbai
and Singapore, a shared-services VPC in each region, the office and the partner.

## Address allocation

The authoritative inventory is `network-plan.csv`.

| Network | CIDR |
|---|---|
| Mumbai dev | 10.0.0.0/16 |
| Mumbai staging | 10.1.0.0/16 |
| Mumbai prod | 10.2.0.0/16 |
| Mumbai shared services | 10.3.0.0/16 |
| Singapore dev | 10.16.0.0/16 |
| Singapore staging | 10.17.0.0/16 |
| Singapore prod | 10.18.0.0/16 |
| Singapore shared services | 10.19.0.0/16 |
| Partner warehouse | 10.100.0.0/16 |
| Office | 192.168.0.0/16 |

The Mumbai dev allocation preserves the existing Lab 2 VPC CIDR
`10.0.0.0/16`. The partner and office ranges are kept separate from all
planned VPC ranges.

## Detailed subnet plan

`subnet-plan.csv` divides Mumbai dev into three Availability Zones and three
tiers. Each AZ has:
- Public load-balancer subnet: /24, 251 usable IPv4 addresses.
- Private application subnet: /20, 4,091 usable IPv4 addresses.
- Isolated database subnet: /24, 251 usable IPv4 addresses.

AWS reserves five IPv4 addresses in every subnet. The /20 app subnet in each
AZ exceeds the requirement of 2,000 usable addresses per AZ.

## Options considered

| Option | Benefits | Trade-offs |
|---|---|---|
| Hierarchical /16 allocation | Easy to summarize, isolate and grow; low overlap risk | Reserves unused address space |
| Ad hoc allocation | Uses address space only when needed | Higher overlap and renumbering risk |

The hierarchical allocation is selected because these networks may later connect
through Transit Gateway or other private connectivity.

## Growth without renumbering

Each VPC receives a reserved /16. New subnets can be allocated from unused
space inside that VPC's /16 without changing existing subnet CIDRs or routes.
For example, additional application capacity can be provided by allocating
another unused /20 in Mumbai dev. Subnets are not enlarged in place.

The Singapore ranges are reserved independently so disaster recovery and
future inter-region connectivity do not require renumbering.

## Validation

Run `./build.sh`. The Python checker reads `network-plan.csv` and compares
every pair of VPC and external network ranges. It fails if any pair overlaps.
The subnet plan is separately printed for review.

A successful plan check is design evidence, not proof that AWS resources
have been deployed.

## Region and tags

The assignment scenario names Mumbai (`ap-south-1`) and Singapore (`ap-southeast-1`). This lab uses those regions. New AWS resources use `Project=bootcamp`, `Owner=Hamza`, and `Env=lab`.
