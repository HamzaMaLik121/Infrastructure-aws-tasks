output "benchmark_volume_id" { value = aws_ebs_volume.benchmark.id }
output "benchmark_volume_iops" { value = aws_ebs_volume.benchmark.iops }
output "benchmark_volume_throughput_mib_s" { value = aws_ebs_volume.benchmark.throughput }
output "baseline_volume_id" { value = aws_ebs_volume.baseline.id }
output "availability_zone" { value = aws_ebs_volume.benchmark.availability_zone }
output "benchmark_instance_id" { value = try(aws_instance.benchmark[0].id, null) }
