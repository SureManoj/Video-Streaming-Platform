# AWS Video Platform – Terraform

This project follows the supplied architecture diagram, with the RDS database changed to **Single-AZ**.

## Resources created

- VPC in `ap-south-1`
- Public subnets in `ap-south-1a` and `ap-south-1b`
- Private application subnets in both AZs
- Private DB subnets in both AZs (required for the RDS DB subnet group)
- Internet Gateway and one NAT Gateway in public subnet `ap-south-1b`
- Internet-facing Application Load Balancer across both public subnets
- EC2 Auto Scaling Group (2 desired instances) across both private application subnets
- Public jump server in `ap-south-1a`, with Systems Manager support
- EFS with mount targets in both application AZs
- Private S3 video bucket and CloudFront distribution using Origin Access Control
- One private MySQL RDS instance in `ap-south-1a`, with `multi_az = false`

## Database design clarification

The RDS DB subnet group includes a subnet in each AZ, but this does **not** create a standby database. The RDS instance is explicitly pinned to `ap-south-1a` and `multi_az = false`. There is only one DB instance.

## Before applying

1. Install Terraform and configure AWS CLI credentials:
   `aws configure`
2. Copy `terraform.tfvars.example` to `terraform.tfvars`.
3. Set a strong database password in your shell, not in the tfvars file:
   - PowerShell: `$env:TF_VAR_db_password="Use-A-Strong-Password-Here"`
   - Linux/macOS: `export TF_VAR_db_password='Use-A-Strong-Password-Here'`
4. Review the cost warning below and verify Free Tier eligibility in your AWS account.

## Commands

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

To remove the resources:

```bash
terraform destroy
```

## HTTPS

By default, the ALB uses HTTP for initial testing. To enable HTTPS, create/request an ACM certificate in **the same region as the ALB (`ap-south-1`)**, validate it, then set `certificate_arn` in `terraform.tfvars`. The HTTP listener will then redirect to HTTPS.

CloudFront uses its default CloudFront certificate and redirects viewer traffic to HTTPS.

## Important Free Tier / cost warning

This is an architecture-faithful learning deployment, **not a fully Free Tier architecture**. An Application Load Balancer, NAT Gateway (plus its public IPv4/EIP and data processing), EFS storage and throughput, CloudFront usage, RDS storage/backups, and multiple EC2 instances can incur charges. The ASG is configured with 2 instances to preserve the two-AZ application design. Check the current AWS pricing and your account's Free Tier terms before applying. A NAT Gateway is often a significant ongoing cost; do not leave this running when you are not using it.

The selected `t3.micro` / `db.t3.micro` sizes are examples only. Free Tier eligibility varies by account age, offer, region, engine, and current AWS terms.

## Notes / assumptions

- The diagram does not specify the application software or database engine. This implementation uses Amazon Linux 2023, Apache HTTP Server, and MySQL as a practical starter.
- The web servers return a test page. Replace the user-data script or bake an AMI to deploy your real application.
- The video bucket is private. Upload objects to S3; CloudFront can read them through Origin Access Control.
- CloudFront uses S3 as its default origin and routes `/app/*` to the ALB as a second origin. The ALB is also directly reachable through its DNS name.
- The jump host is configured for AWS Systems Manager. SSH is disabled unless you set `ssh_allowed_cidr` and an existing `key_pair_name`.
- This is a starter project. Run `terraform plan`, inspect the proposed resources, and test in a non-production account before using it for production.
