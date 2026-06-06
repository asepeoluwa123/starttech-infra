data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_ecr_repository" "backend" {
  name                 = lower("${var.project_name}-${var.environment}-backend")
  image_tag_mutability = "MUTABLE"
  tags = {
    Name        = "${var.project_name}-${var.environment}-backend-repo"
    Environment = var.environment
  }
}
resource "aws_security_group" "bastion" {
  name        = "${var.project_name}-${var.environment}-bastion-sg"
  description = "Allow SSH access to bastion"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # or restrict to your IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}



resource "aws_security_group" "alb" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Allow HTTP traffic to ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "app" {
  name        = "${var.project_name}-${var.environment}-app-sg"
  description = "Allow backend traffic from ALB and Redis"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "redis" {
  name        = "${var.project_name}-${var.environment}-redis-sg"
  description = "Redis access for backend instances"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb" "app" {
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false
  tags = {
    Name        = "${var.project_name}-${var.environment}-alb"
    Environment = var.environment
  }
}

resource "aws_lb_target_group" "backend" {
  name        = "${var.project_name}-${var.environment}-backend-tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  health_check {
    path                = var.health_check_path
    matcher             = "200-399"
    interval            = 30
    protocol            = "HTTP"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
  tags = {
    Environment = var.environment
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}

resource "aws_iam_role" "ec2" {
  name = "${var.project_name}-${var.environment}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "ec2_cloudwatch" {
  name = "${var.project_name}-${var.environment}-cloudwatch-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_attach" {
  role       = aws_iam_role.ec2.name
  policy_arn = aws_iam_policy.ec2_cloudwatch.arn
}

resource "aws_iam_role_policy_attachment" "ec2_ecr_attach" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-${var.environment}-ec2-profile"
  role = aws_iam_role.ec2.name
}

resource "aws_launch_template" "backend" {
  name_prefix   = "${var.project_name}-${var.environment}-"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = var.backend_instance_type

  network_interfaces {
  security_groups = [aws_security_group.app.id]
  associate_public_ip_address = false
}

  user_data = base64encode(<<-EOT
#!/bin/bash
set -euo pipefail
exec > >(tee /var/log/user-data.log) 2>&1

echo "[user-data] starting"
yum update -y
amazon-linux-extras install docker -y
yum install -y awscli
service docker start
usermod -a -G docker ec2-user

echo "[user-data] aws version: $(aws --version 2>&1 | tr '\n' ' ')"

if aws ecr get-login-password --region ${var.aws_region} >/tmp/ecr_password 2>/tmp/ecr_login_err; then
  cat /tmp/ecr_password | docker login --username AWS --password-stdin ${aws_ecr_repository.backend.repository_url}
  echo "[user-data] ECR login succeeded"
else
  echo "[user-data] ECR get-login-password failed"
  cat /tmp/ecr_login_err
  echo "[user-data] trying aws ecr get-login fallback"
  if ! eval "$(aws ecr get-login --region ${var.aws_region} --no-include-email)"; then
    echo "[user-data] aws ecr get-login fallback failed"
    exit 1
  fi
fi

echo "[user-data] starting backend container"
docker run -d --name backend --restart unless-stopped \
  -p 8080:8080 \
  -e MONGO_URI='${var.mongodb_uri}' \
  -e REDIS_ENDPOINT='${aws_elasticache_cluster.redis.cache_nodes[0].address}' \
  --log-driver=awslogs \
  --log-opt awslogs-region=${var.aws_region} \
  --log-opt awslogs-group=${var.cloudwatch_log_group_name} \
  --log-opt awslogs-stream=backend \
  ${aws_ecr_repository.backend.repository_url}:${var.backend_image_tag}

echo "[user-data] waiting for local /health"
for i in {1..10}; do
  if curl -sS --max-time 5 http://127.0.0.1:8080/health >/dev/null; then
    echo "[user-data] local health check passed"
    break
  fi
  echo "[user-data] waiting for backend ($${i})"
  sleep 5
done

echo "[user-data] finished"
EOT
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "${var.project_name}-${var.environment}-backend-instance"
      Environment = var.environment
    }
  }
}

resource "aws_autoscaling_group" "backend" {
name                      = "${var.project_name}-${var.environment}-asg"
max_size                  = var.max_size
min_size                  = var.min_size
desired_capacity          = var.desired_capacity
vpc_zone_identifier       = var.private_subnet_ids

launch_template {
id      = aws_launch_template.backend.id
version = "$Latest"
}

target_group_arns         = [aws_lb_target_group.backend.arn]
health_check_type         = "ELB"
health_check_grace_period = 120

tag {
key                 = "Name"
value               = "${var.project_name}-${var.environment}-backend-asg"
propagate_at_launch = true
}
}

resource "aws_autoscaling_policy" "scale_up" {
  name                   = "${var.project_name}-${var.environment}-cpu-scale-up"
  autoscaling_group_name = aws_autoscaling_group.backend.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60.0
  }
}

resource "aws_elasticache_subnet_group" "redis" {
  name       = "${var.project_name}-${var.environment}-redis-subnet-group"
  subnet_ids = var.private_subnet_ids
}

resource "aws_elasticache_cluster" "redis" {
  cluster_id         = "${var.project_name}-${var.environment}-redis"
  engine             = "redis"
  engine_version     = "7.0"
  node_type          = "cache.t3.micro"
  num_cache_nodes    = 1

  subnet_group_name  = aws_elasticache_subnet_group.redis.name
  security_group_ids = [aws_security_group.redis.id]
  parameter_group_name = "default.redis7"
  port               = 6379

  tags = {
    Name        = "${var.project_name}-${var.environment}-redis"
    Environment = var.environment
  }
}