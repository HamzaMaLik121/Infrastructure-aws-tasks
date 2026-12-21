# N7 evidence procedure

1. Apply N2 before planning N7.
2. Obtain the N2 private app route-table IDs and populate `dev_route_table_ids`.
3. Run `build.sh` and review the saved plan. Do not apply until the plan is reviewed.
4. After deployment, inspect all four VPC attachments and the four TGW route tables.
5. Verify dev-to-shared and prod-to-shared paths, and verify dev-to-prod is not routed.
6. Verify partner routes contain only the three tasks-api subnet prefixes.
7. Verify private DNS associations and resolve service records after actual endpoint names are configured.
8. Do not mark the partner API test passed until the real listener port and API target security-group attachment are confirmed.
9. Complete `connectivity-matrix.csv` with actual results and evidence file paths.
10. Tear down N7 resources the same day and retain the teardown output.
