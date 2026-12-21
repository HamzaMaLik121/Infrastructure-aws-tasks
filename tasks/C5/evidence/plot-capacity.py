#!/usr/bin/env python3
"""Plot k6 request rate and ASG capacity observations from capacity-observation.csv."""
import csv, sys
from pathlib import Path
import matplotlib.pyplot as plt

path = Path(sys.argv[1] if len(sys.argv) > 1 else 'capacity-observation.csv')
rows = list(csv.DictReader(path.open()))
rows = [r for r in rows if r.get('utc_timestamp')]
if not rows:
    raise SystemExit('No timestamped rows yet; fill capacity-observation.csv after the load test.')
labels = [r['phase'] for r in rows]
request = [float(r['request_rate'] or 0) for r in rows]
stable = [float(r['stable_in_service'] or 0) for r in rows]
canary = [float(r['canary_desired'] or 0) for r in rows]
fig, ax = plt.subplots(figsize=(11, 5))
ax.plot(labels, request, marker='o', label='Request rate (req/s)')
ax.plot(labels, stable, marker='s', label='Stable in-service instances')
ax.plot(labels, canary, marker='^', label='Canary desired instances')
ax.set_title('Rahbar capacity vs traffic — observed test data')
ax.set_ylabel('Requests/sec or instance count')
ax.set_xlabel('Test phase')
ax.grid(True, alpha=0.3)
ax.legend()
fig.tight_layout()
out = path.with_name('capacity-vs-load.png')
fig.savefig(out, dpi=160)
print(out)
