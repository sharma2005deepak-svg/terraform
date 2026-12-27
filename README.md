# AWS VPC with Terraform and GitHub Actions

A learning project that provisions an AWS VPC using Terraform and deploys it through GitHub Actions using AWS IAM access keys stored as GitHub repository secrets.

## Resources created

- 1 VPC (`10.0.0.0/16`)
- 2 public subnets across two available Availability Zones
- 2 private subnets across two available Availability Zones
- 1 Internet Gateway
- 1 public route table and subnet associations
- 1 private route table and subnet associations
- Optional 1 NAT Gateway and Elastic IP (enabled by default)
- 1 example security group

The security group is created as an example and is not attached to an EC2 instance.

## Prerequisites

- AWS account
- Terraform 1.10.0 or later
- AWS CLI v2
- Git and GitHub account
- An IAM user/access key with permissions to manage the listed VPC resources, the state S3 bucket, and DynamoDB lock table

## 1. Configure AWS CLI locally

In PowerShell:

```powershell
aws configure
aws sts get-caller-identity
```

Never commit AWS credentials or put them in `.tf` files.

## 2. Create the Terraform remote-state backend

Choose a globally unique S3 bucket name. Example:

```powershell
.\scripts\bootstrap-backend.ps1 -BucketName "replace-with-a-unique-bucket-name"
```

The script creates an encrypted, versioned, public-access-blocked S3 bucket and a DynamoDB lock table.

Rename `backend.tf.example` to `backend.tf`, then replace the example bucket name in `backend.tf` with the bucket you created. The backend bucket and lock table must exist before running `terraform init`.

> Keep the backend bucket. Do not delete it while Terraform state is needed.

## 3. Run locally first (recommended)

```powershell
terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply
```

Review the plan before applying. To remove the VPC resources later:

```powershell
terraform destroy
```

The S3 backend bucket and DynamoDB lock table are separate bootstrap resources and are not destroyed by `terraform destroy`.

## 4. Configure GitHub repository secrets

In GitHub: **Repository → Settings → Secrets and variables → Actions → New repository secret**

Add:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

Use a dedicated IAM user and least-privilege permissions. Do not paste credentials into the repository, workflow YAML, or screenshots. Rotate/revoke keys if exposed.

## 5. Push to GitHub

Create a repository, then from this project directory:

```powershell
git init
git add .
git commit -m "Add Terraform AWS VPC project"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/terraform-aws-vpc-cicd.git
git push -u origin main
```

The workflow runs on pushes to `main` and can also be started manually from the Actions tab.

## Important cost and safety notes

- NAT Gateway has hourly and data-processing charges. It is enabled by default. For a lower-cost lab, set `create_nat_gateway = false` in `terraform.tfvars` before applying. Private subnets then have no default internet route.
- An Elastic IP associated with a running NAT Gateway is generally charged as part of the NAT Gateway usage; AWS pricing can change.
- `terraform apply` runs automatically on pushes to `main` in this sample workflow. Protect the branch and use GitHub Environment required reviewers if you want approval before production applies.
- The workflow uses long-lived AWS access keys because this project was configured that way at the user's request. OIDC is generally safer and preferred for GitHub Actions.
- The example security group allows public HTTP/HTTPS ingress when enabled. It does not expose any compute instance by itself. SSH is disabled unless a trusted CIDR is supplied.
- Keep Terraform state private. It may contain sensitive infrastructure details.

## Troubleshooting

- `BucketAlreadyExists`: choose another globally unique S3 bucket name.
- `AccessDenied`: check IAM permissions for VPC, S3 state operations, and DynamoDB lock operations.
- `Error acquiring the state lock`: ensure the DynamoDB table exists and the IAM user has the required table permissions.
- `terraform init` backend error: confirm `backend.tf` exists and its bucket/table/region match the resources created by the bootstrap script.
