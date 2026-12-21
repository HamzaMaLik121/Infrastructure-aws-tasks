output "alb_dns_name" { value = module.platform.alb_dns_name }
output "vpc_id" { value = module.platform.vpc_id }
output "stable_asg_name" { value = module.platform.stable_asg_name }
output "canary_asg_name" { value = module.platform.canary_asg_name }
output "log_bucket" { value = module.platform.log_bucket }
output "https_enabled" { value = module.platform.https_enabled }
output "global_accelerator_ips" { value = module.platform.global_accelerator_ips }
