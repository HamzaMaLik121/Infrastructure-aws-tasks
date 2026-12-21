#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p evidence/public-ipv4

echo "Discovering enabled AWS regions..."

REGIONS=$(
  aws ec2 describe-regions \
    --all-regions \
    --query "Regions[?OptInStatus=='opt-in-not-required' || OptInStatus=='opted-in'].RegionName" \
    --output text
)

if [[ -z "$REGIONS" || "$REGIONS" == "None" ]]; then
  echo "ERROR: No enabled AWS regions found."
  exit 1
fi

for REGION in $REGIONS; do
  echo "Auditing $REGION..."
  DIR="evidence/public-ipv4/$REGION"
  mkdir -p "$DIR"

  aws ec2 describe-addresses --region "$REGION" --output json > "$DIR/addresses.json"
  aws ec2 describe-instances --region "$REGION" --output json > "$DIR/instances.json"
  aws ec2 describe-network-interfaces --region "$REGION" --output json > "$DIR/network-interfaces.json"
  aws ec2 describe-nat-gateways --region "$REGION" --output json > "$DIR/nat-gateways.json"
  aws elbv2 describe-load-balancers --region "$REGION" --output json > "$DIR/elbv2.json"
  aws elb describe-load-balancers --region "$REGION" --output json > "$DIR/classic-elb.json"
done

python3 - <<'PY'
import glob
import json
import os

inventory = {}

def add(ip, region, service, resource, detail=""):
    if not ip:
        return
    entry = inventory.setdefault(ip, {"regions": set(), "uses": []})
    entry["regions"].add(region)
    description = f"{service}: {resource}"
    if detail:
        description += f" ({detail})"
    if description not in entry["uses"]:
        entry["uses"].append(description)

for base in glob.glob("evidence/public-ipv4/*"):
    if not os.path.isdir(base):
        continue

    region = os.path.basename(base)

    def load(filename, key):
        with open(os.path.join(base, filename)) as f:
            return json.load(f).get(key, [])

    for item in load("addresses.json", "Addresses"):
        add(item.get("PublicIp"), region, "Elastic IP",
            item.get("AllocationId", "unknown"),
            "associated" if item.get("AssociationId") else "unattached")

    for eni in load("network-interfaces.json", "NetworkInterfaces"):
        association = eni.get("Association") or {}
        add(association.get("PublicIp"), region, "ENI",
            eni.get("NetworkInterfaceId", "unknown"),
            eni.get("Description", ""))

    for reservation in load("instances.json", "Reservations"):
        for instance in reservation.get("Instances", []):
            add(instance.get("PublicIpAddress"), region, "EC2",
                instance.get("InstanceId", "unknown"))

    for nat in load("nat-gateways.json", "NatGateways"):
        for address in nat.get("NatGatewayAddresses", []):
            add(address.get("PublicIp"), region, "NAT gateway",
                nat.get("NatGatewayId", "unknown"))

    for lb in load("elbv2.json", "LoadBalancers"):
        for zone in lb.get("AvailabilityZones", []):
            for address in zone.get("LoadBalancerAddresses", []):
                add(address.get("IpAddress"), region, "ELBv2",
                    lb.get("LoadBalancerArn", "unknown"))

print("\nPUBLIC IPv4 INVENTORY")
print("=" * 60)

for ip, entry in sorted(inventory.items()):
    print(f"\n{ip} | {', '.join(sorted(entry['regions']))}")
    for use in entry["uses"]:
        print(" -", use)

count = len(inventory)
print("\nDistinct IPv4 addresses identified:", count)
print(f"Estimated monthly cost: ${count * 0.005 * 730:.2f}")
print("Rate: $0.005/address/hour, estimated at 730 hours/month.")
print("Review service-managed addresses and Classic ELB DNS records separately.")
PY
