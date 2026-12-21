# C3 evidence

Terraform provisions encrypted 100-GiB gp3 baseline and 12,000-IOPS/500-MiB/s test volumes. Set `benchmark_subnet_id` to a subnet in the intended test AZ to additionally launch a temporary r6i.2xlarge fio host and attach both volumes. Run the generated `/usr/local/bin/run-ebs-benchmark` through SSM, record fio output, compare with the instance EBS limits, modify volume performance while mounted, then run this task's teardown immediately. Do not leave the benchmark instance or high-performance volume running.
