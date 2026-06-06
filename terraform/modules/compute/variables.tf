variable "project_name" {
  type        = string
  description = "Project name for resource naming"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "prod"
}

variable "aws_region" {
  type        = string
  description = "AWS region for deployment"
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs for the ALB"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for backend EC2 and Redis"
}

variable "backend_instance_type" {
  type        = string
  description = "EC2 instance type for backend servers"
  default     = "t3.micro"
}

variable "min_size" {
  type        = number
  description = "Minimum number of backend instances"
  default     = 1
}

variable "max_size" {
  type        = number
  description = "Maximum number of backend instances"
  default     = 3
}

variable "desired_capacity" {
  type        = number
  description = "Desired number of backend instances"
  default     = 1
}

variable "backend_image_tag" {
  type        = string
  description = "Docker image tag for backend deployment"
  default     = "latest"
}

variable "mongodb_uri" {
  type        = string
  description = "MongoDB Atlas connection URI"
}

variable "health_check_path" {
  type        = string
  description = "Backend ALB health check path"
  default     = "/health"
}

variable "cloudwatch_log_group_name" {
  type        = string
  description = "CloudWatch log group name for container logs"
  default     = "/starttech/backend"
}
variable "key_pair" {
  description = "EC2 SSH key pair name"
  type        = string
}