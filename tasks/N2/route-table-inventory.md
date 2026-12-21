# N2 route-table inventory

| Route table | Associated subnets | Routes | Purpose |
|---|---|---|---|
| `N2-public-rt` | public-a, public-b, public-c | VPC local; `0.0.0.0/0 -> IGW` | Internet-facing load balancers only. |
| `N2-app_a-rt`, `N2-app_b-rt`, `N2-app_c-rt` | One app subnet in each AZ | VPC local only in N2; N3 later adds `0.0.0.0/0 -> Regional NAT` | Private app servers. No direct IGW route. |
| `N2-db_a-rt`, `N2-db_b-rt`, `N2-db_c-rt` | One database subnet in each AZ | VPC local only | Database tier cannot route outside the VPC. Do not add a default route. |

AWS automatically creates the VPC-local route. N2 deliberately adds only one internet route, on the public route table. N3 modifies only app route tables; database route tables remain local-only.
