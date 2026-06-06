variable "aws_region" {
  type        = string
  description = "AWS region to deploy into"
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  description = "Project name for resource naming"
  default     = "starttech"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "prod"
}

variable "vpc_cidr" {
  type        = string
  description = "Primary VPC CIDR block"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets"
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}

variable "backend_instance_type" {
  type        = string
  description = "Instance type for backend EC2 nodes"
  default     = "t3.micro"
}

variable "min_size" {
  type        = number
  description = "Minimum backend instance count"
  default     = 1
}

variable "max_size" {
  type        = number
  description = "Maximum backend instance count"
  default     = 3
}

variable "desired_capacity" {
  type        = number
  description = "Desired backend instance count"
  default     = 1
}

variable "backend_image_tag" {
  type        = string
  description = "Docker image tag used by the backend ASG"
  default     = "latest"
}

variable "mongodb_uri" {
  type        = string
  description = "MongoDB Atlas connection URI for the backend"
  default     = "mongodb+srv://<username>:<password>@cluster0.mongodb.net/starttech?retryWrites=true&w=majority"
}

variable "backend_log_group_name" {
  type        = string
  description = "CloudWatch Logs group name for backend container logs"
  default     = "/starttech/backend"
}
variable "key_pair" {
  description = "EC2 key pair name"
  type        = string
}