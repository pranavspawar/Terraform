# 🚀 Terraform on AWS – Multi-Environment Infrastructure

**Infrastructure as Code project demonstrating reusable Terraform modules and environment-specific AWS provisioning across Development, Staging/Test, and Production.**

![Terraform](https://img.shields.io/badge/IaC-Terraform-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900?logo=amazonaws&logoColor=white)
![EC2](https://img.shields.io/badge/Compute-Amazon_EC2-FF9900?logo=amazonec2&logoColor=white)
![S3](https://img.shields.io/badge/Storage-Amazon_S3-569A31?logo=amazons3&logoColor=white)
![DynamoDB](https://img.shields.io/badge/Database-DynamoDB-4053D6?logo=amazondynamodb&logoColor=white)
![Workspaces](https://img.shields.io/badge/Environments-Terraform_Workspaces-7B42BC?logo=terraform&logoColor=white)
![Modules](https://img.shields.io/badge/Design-Reusable_Modules-0A7EA4?logo=terraform&logoColor=white)

---

## ✨ Terraform Highlights

- 🏗️ **Infrastructure as Code:** Define and manage AWS infrastructure using Terraform.
- 🌍 **Multi-Environment Provisioning:** Maintain separate `dev`, `stg-test`, and `prod` configurations with Terraform workspaces.
- ♻️ **Reusable Modules:** Organize infrastructure into EC2, S3, and DynamoDB modules.
- ⚙️ **Environment-Based Scaling:** Configure different EC2 instance types and resource counts for each workspace.
- ☁️ **AWS Integration:** Provision cloud resources through the Terraform AWS provider.
- 🔍 **Controlled Deployment Workflow:** Use `init`, `validate`, `plan`, and `apply` to review infrastructure changes before provisioning.

> **Project scope:** The repository contains Terraform configurations for the resources listed below. The environment values represent configured targets, not proof that those resources are currently deployed in AWS.

---

## 🏗️ Architecture

![Terraform AWS multi-environment architecture](docs/terraform-multi-environment-architecture.svg)

The editable diagram source is available at [`docs/terraform-multi-environment-architecture.mmd`](docs/terraform-multi-environment-architecture.mmd).

---

## 🌍 Environment Configuration

The following values are defined in `dev-test-prod-multienv/modules/main.tf`.

| 🏷️ Workspace | 🖥️ EC2 Instances | ⚙️ Instance Type | 🪣 S3 Buckets | 🗄️ DynamoDB Tables |
|---|---:|---|---:|---:|
| **Development** (`dev`) | 1 | `t2.micro` | 1 | 1 |
| **Staging/Test** (`stg-test`) | 2 | `t2.small` | 2 | 1 |
| **Production** (`prod`) | 3 | `t2.medium` | 2 | 2 |

---

## 🛠️ Tech Stack

| 🔧 Area | 🚀 Technologies |
|---|---|
| 🏗️ Infrastructure as Code | Terraform |
| ☁️ Cloud Provider | AWS |
| 🖥️ Compute | Amazon EC2 |
| 🪣 Object Storage | Amazon S3 |
| 🗄️ NoSQL Database | Amazon DynamoDB |
| ♻️ Reusability | Terraform Modules |
| 🌍 Environment Management | Terraform Workspaces |

**Configuration versions:** Terraform CLI `>= 1.15.0` · AWS provider `6.57.1` · Region `us-west-1`.

---

## 📁 Repository Structure

```text
Terraform/
├── dev-test-prod-multienv/
│   └── modules/
│       ├── main.tf
│       ├── ec2/
│       ├── s3/
│       └── dynamodb/
├── terraform-ec2-creation/
├── terraform.tf
├── docs/
│   ├── terraform-multi-environment-architecture.svg
│   └── terraform-multi-environment-architecture.mmd
└── README.md
```

---

## 🚀 Getting Started

### 📋 Prerequisites

- Terraform CLI
- AWS CLI
- An AWS account with the required IAM permissions
- AWS credentials configured through a profile, environment variables, or another supported credential provider

Verify your setup:

```bash
terraform version
aws --version
aws sts get-caller-identity
```

### ⚙️ Initialize and Validate

Run these commands from the multi-environment root module:

```bash
cd dev-test-prod-multienv/modules

# Initialize Terraform
terraform init

# Format and validate configuration
terraform fmt -recursive
terraform validate
```

### 🌍 Select an Environment

Create a workspace once, or select it if it already exists:

```bash
# Create the development workspace (first time only)
terraform workspace new dev

# Select an existing workspace
terraform workspace select dev

# View the active workspace
terraform workspace show
```

The supported workspace names in this configuration are `dev`, `stg-test`, and `prod`.

### 🔍 Plan and Apply

```bash
# Review proposed infrastructure changes
terraform plan

# Apply only after reviewing the plan
terraform apply

# Inspect Terraform-managed resources and outputs
terraform state list
terraform output
```

**Important:** Before applying, verify the AWS account, region, selected workspace, planned changes, and any destructive actions. Never commit AWS credentials, secrets, Terraform state files, or sensitive `.tfvars` files.

### 🧹 Destroy an Environment

Select the intended workspace and review the destroy plan before confirming:

```bash
terraform workspace select dev
terraform plan -destroy
terraform destroy
```

---

## 🔐 Best Practices & Improvement Areas

- **State Management:** Review the current backend configuration. For team environments, consider an encrypted S3 backend, supported state locking, restricted IAM access, and bucket versioning.
- **Provider Consistency:** Commit `.terraform.lock.hcl` to keep provider selections reproducible.
- **Module Portability:** The current multi-environment configuration uses absolute local module paths. Consider replacing them with relative paths such as `./ec2`, `./s3`, and `./dynamodb` after confirming the module layout.
- **Environment Isolation:** Terraform workspaces are not a security boundary. Consider separate AWS accounts or stronger access controls for production.
- **Sensitive Data:** Keep credentials, secrets, state files, and sensitive variable files out of source control.

---

## 🔄 CI/CD – Recommended Next Step

A GitHub Actions workflow was not verified in this repository review. A future pull-request pipeline could include:

1. 🧹 `terraform fmt -check -recursive`
2. ⚙️ `terraform init -backend=false`
3. ✅ `terraform validate`
4. 🔐 IaC security and lint checks using tools such as Checkov or TFLint

For deployment automation, use GitHub Actions OIDC federation with a narrowly scoped AWS IAM role instead of long-lived AWS access keys. Protect production deployments with an approval gate.

---

## 💡 What This Project Demonstrates

- 🏗️ Writing infrastructure as code with Terraform.
- 🌍 Managing environment-specific infrastructure using workspaces.
- ♻️ Building reusable Terraform modules.
- ☁️ Defining AWS compute, storage, and database resources.
- ⚙️ Parameterizing resource counts and EC2 instance types.
- 🔍 Reviewing infrastructure changes through Terraform plans.
- 🔐 Understanding state management, IAM permissions, and safe deployment practices.

---

## 👨‍💻 Author

**Pranav Pawar**

[![GitHub](https://img.shields.io/badge/GitHub-pranavspawar-181717?logo=github&logoColor=white)](https://github.com/pranavspawar)

**Terraform | AWS | Infrastructure as Code | Cloud Automation**

---

*This README describes the repository configuration. Configured resource counts do not guarantee that infrastructure is deployed. Always review the Terraform plan before provisioning or destroying AWS resources.*
