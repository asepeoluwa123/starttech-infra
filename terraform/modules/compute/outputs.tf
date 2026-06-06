output "alb_dns_name" {
  value = aws_lb.app.dns_name
}

output "alb_arn" {
  value = aws_lb.app.arn
}

output "backend_asg_name" {
  value = aws_autoscaling_group.backend.name
}

output "ecr_repository_url" {
  value = aws_ecr_repository.backend.repository_url
}

output "redis_endpoint_address" {
  value = aws_elasticache_cluster.redis.cache_nodes[0].address
}

output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "app_security_group_id" {
  value = aws_security_group.app.id
}

output "alb_arn_suffix" {
  value = aws_lb.app.arn_suffix
}
