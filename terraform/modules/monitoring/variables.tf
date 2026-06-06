variable "project_name" {
  type        = string
  description = "Project name for monitoring resources"
}

variable "environment" {
  type        = string
  description = "Deployment environment for monitoring resources"
  default     = "prod"
}

variable "aws_region" {
  type        = string
  description = "AWS region for CloudWatch metrics and dashboards"
}

variable "autoscaling_group_name" {
  type        = string
  description = "Auto Scaling Group name for backend instances"
}

variable "alb_arn_suffix" {
  type        = string
  description = "ARN suffix for the Application Load Balancer"
}

variable "backend_log_group_name" {
  type        = string
  description = "CloudWatch Logs group name for backend container logs"
  default     = "/starttech/backend"
}
