# starttech-infra

Infrastructure repository for StartTech.

## Structure

- `.github/workflows` - deployment pipeline
- `terraform` - core infrastructure as code
- `scripts` - automation scripts
- `monitoring` - CloudWatch and monitoring definitions

## Usage

1. Customize `terraform/terraform.tfvars` from `terraform/terraform.tfvars.example`
2. Set AWS secrets in GitHub: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`
3. Run `bash scripts/deploy-infrastructure.sh`

## Terraform Modules

- `networking` - VPC, public/private subnets, and routing
- `storage` - S3 frontend bucket and CloudFront distribution
- `compute` - EC2 autoscaling backend, ALB, ECR repo, and ElastiCache Redis
- `monitoring` - CloudWatch logs, alarms, and dashboard
