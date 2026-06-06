output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.networking.private_subnet_ids
}

output "frontend_bucket_name" {
  description = "S3 bucket used for frontend hosting"
  value       = module.storage.frontend_bucket_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID for the frontend"
  value       = module.storage.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.storage.cloudfront_domain_name
}

output "alb_dns_name" {
  description = "DNS name for the backend load balancer"
  value       = module.compute.alb_dns_name
}

output "ecr_repository_url" {
  description = "ECR repository URL for backend images"
  value       = module.compute.ecr_repository_url
}

output "redis_endpoint" {
  description = "Redis endpoint address"
  value       = module.compute.redis_endpoint_address
}

output "backend_log_group" {
  description = "CloudWatch log group for backend logs"
  value       = module.monitoring.backend_log_group_name
}

output "monitoring_dashboard" {
  description = "CloudWatch dashboard name"
  value       = module.monitoring.dashboard_name
}
