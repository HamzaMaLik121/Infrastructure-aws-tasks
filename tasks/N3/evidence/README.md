# N3 evidence

1. Save `terraform output -json` showing Regional NAT ID and three registered EIPs.
2. Run `./test-egress.sh DB_ROUTE_TABLE_ID INSTANCE_ID:EXPECTED_EIP INSTANCE_ID:EXPECTED_EIP INSTANCE_ID:EXPECTED_EIP`. Use one app instance in each AZ. The script checks the DB route table has no default route and verifies each app's observed public egress IP.
3. Replace one app instance (not the NAT/EIP) and rerun the test; the expected egress IP must remain unchanged.
4. Record AZ-loss behavior from the manual three-AZ Regional NAT configuration. A failed AZ loses its own local workload; other active AZs retain their configured NAT/EIP.
5. After screenshots, run `./teardown.sh`, then confirm no NAT Gateway and no allocated EIPs remain.
6. Complete the three-design cost comparison using current AWS Pricing Calculator values and actual traffic volume.
