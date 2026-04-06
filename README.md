# DevOps Code Snippets Library

Reusable code snippets for Terraform, CI/CD, Prometheus, and system monitoring.

## Directory Structure

```
.
├── terraform/          # Terraform snippets
│   ├── ec2-secure.tf
│   ├── s3-bucket.tf
│   ├── rds-postgres.tf
│   ├── iam-role.tf
│   └── vpc-complete.tf
├── ci/                  # CI/CD pipeline snippets
│   ├── terraform-ci.yml
│   ├── python-test.yml
│   └── deploy-ssh.yml
├── scripts/             # Shell scripts
│   ├── health-check.sh
│   ├── backup-s3.sh
│   └── log-rotate.sh
└── promql/              # Prometheus queries
    ├── latency.promql
    ├── errors.promql
    └── system.promql
```

## Quick Reference

### Spin up secure EC2 with Terraform
```hcl
module "ec2" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "5.0.0"
  
  name = "secure-api-server"
  instance_type = "t3.small"
  ami = "ami-0c55b159cbfafe1f0"
  
  vpc_security_group_ids = [aws_security_group.api.id]
  iam_instance_profile = aws_iam_instance_profile.api.name
  
  tags = { Environment = "production" }
}
```

### GitLab CI for Terraform
```yaml
terraform:
  script:
    - terraform init
    - terraform plan -out=tfplan
    - terraform apply -auto-approve tfplan
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

### PromQL for latency
```promql
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))
```

### Health check script
```bash
#!/bin/bash
curl -f http://localhost:5000/health || systemctl restart api
```
