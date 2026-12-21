#!/usr/bin/env python3
import csv
import ipaddress
import itertools
import sys
from pathlib import Path

plan_file = Path(__file__).with_name("network-plan.csv")

with plan_file.open(newline="") as f:
    rows = list(csv.DictReader(f))

if not rows:
    sys.exit("FAIL: network-plan.csv is empty")

networks = {}
for row in rows:
    name = row["network"].strip()
    cidr = row["cidr"].strip()
    try:
        networks[name] = ipaddress.ip_network(cidr, strict=True)
    except ValueError as exc:
        sys.exit(f"FAIL: invalid CIDR for {name}: {exc}")

if len(networks) != len(rows):
    sys.exit("FAIL: duplicate network names found")

errors = []
checks = 0

for (name_a, net_a), (name_b, net_b) in itertools.combinations(networks.items(), 2):
    checks += 1
    if net_a.overlaps(net_b):
        errors.append(f"OVERLAP: {name_a} {net_a} conflicts with {name_b} {net_b}")

for row in rows:
    print(f'{row["network"]:22} {row["cidr"]:18} {row["region"]:12} {row["purpose"]}')

if errors:
    print("\n".join(errors))
    sys.exit(1)

print(f"\nPASS: {len(networks)} networks; {checks} pairwise checks; zero overlaps.")
