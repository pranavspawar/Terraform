# Terraform on AWS – Multi-Environment Infrastructure

An Infrastructure as Code project using **Terraform** and the **AWS provider** to define AWS infrastructure for Development, Staging/Test, and Production environments. The primary configuration uses Terraform workspaces and reusable modules for EC2, S3, and DynamoDB.

## Project overview

This repository contains two examples:

- `dev-test-prod-multienv/` – workspace-driven multi-environment infrastructure (primary project).
- `terraform-ec2-creation/` – a separate EC2 provisioning example.

## Architecture

The flow below shows how the selected Terraform workspace determines module inputs and the AWS resources managed by Terraform.

```mermaid
flowchart TB
    A["Developer<br/>Git clone / code change"] --> B["Terraform CLI"]
    B --> C["Select workspace<br/>dev / stg-test / prod"]
    C --> D["Root configuration<br/>local.env + local.current"]
    D --> E["Environment-specific inputs<br/>counts + EC2 instance type"]
    E --> F["Reusable Terraform modules"]
    F --> G["EC2 module"]
    F --> H["S3 module"]
    F --> I["DynamoDB module"]
    G --> J["AWS resources<br/>EC2 instances"]
    H --> K["AWS resources<br/>S3 buckets"]
    I --> L["AWS resources<br/>DynamoDB tables"]
    M["AWS provider<br/>us-west-1"] --> J
    M --> K
    M --> L
    N["Terraform state<br/>tracks managed resources"] <--> B
```

Editable diagram source: [`docs/terraform-multi-environment-architecture.mmd`](docs/terraform-multi-environment-architecture.mmd).

## Environment configuration

The following values are defined in `dev-test-prod-multienv/modules/main.tf`.

| Workspace | EC2 instances | Instance type | S3 buckets | DynamoDB tables |
|---|---:|---|---:|---:|
| `dev` | 1 | `t2.micro` | 1 | 1 |
| `stg-test` | 2 | `t2.small` | 2 | 1 |
| `prod` | 3 | `t2.medium` | 2 | 2 |

These are configuration targets, not confirmation that resources are currently deployed. Actual provisioning depends on AWS credentials, IAM permissions, Terraform state, quotas, and a successful `terraform apply`.

## Technology stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code and lifecycle management |
| AWS provider | Communicates with AWS APIs |
| Terraform workspaces | Select environment-specific configuration |
| Terraform modules | Reuse EC2, S3, and DynamoDB resource definitions |
| Amazon EC2 | Compute |
| Amazon S3 | Object storage |
| Amazon DynamoDB | NoSQL database |

The root provider configuration specifies Terraform CLI `>= 1.15.0`, AWS provider `6.57.1`, and region `us-west-1`.

## Repository structure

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
│   └── terraform-multi-environment-architecture.mmd
└── README.md
```

## Prerequisites

- Terraform CLI
- AWS CLI
- An AWS account and IAM permissions for the resources in the configuration
- AWS credentials configured using a profile, environment variables, or another supported credential provider

Verify the tools and active AWS identity:

```bash
terraform version
aws --version
aws sts get-caller-identity
```

Never commit AWS access keys, secrets, Terraform state files, or sensitive `.tfvars` files.

## Deploy the multi-environment configuration

Run the following commands from the multi-environment root module:

```bash
cd dev-test-prod-multienv/modules

# Initialize providers and modules
terraform init

# Format and validate
terraform fmt -recursive
terraform validate

# Create a workspace (run once per environment)
terraform workspace new dev

# Or select an existing workspace
terraform workspace select dev

# Review planned changes before applying
terraform plan
terraform apply

# Inspect the active workspace and managed resources
terraform workspace show
terraform state list
terraform output
```

Use only the workspace names defined by the configuration: `dev`, `stg-test`, and `prod`. Before applying, confirm the AWS account, region, workspace, resource changes, and any destructive actions.

To remove an environment, select its workspace and inspect the destroy plan first:

```bash
terraform workspace select dev
terraform plan -destroy
terraform destroy
```

## Implementation notes and recommended improvements

- **Module portability:** the current multi-environment configuration uses absolute local module paths. Replace them with paths relative to the root module (for example, `./ec2`, `./s3`, and `./dynamodb`) after confirming the module directory layout.
- **State management:** review whether a remote backend is configured. For team use, consider an encrypted S3 backend, supported state locking, restricted IAM access, bucket versioning, and recovery controls.
- **Lock file:** commit `.terraform.lock.hcl` to keep provider selections reproducible. Ignore local `.terraform/` directories and state files.
- **Environment isolation:** Terraform workspaces are not a security boundary. Consider separate AWS accounts or stronger access controls for production.

## CI/CD recommendations

No GitHub Actions workflow was verified as part of this project review. A useful next step is a pull-request workflow that runs:

1. `terraform fmt -check -recursive`
2. `terraform init -backend=false`
3. `terraform validate`
4. IaC security and lint checks, such as Checkov or TFLint

For deployment automation, prefer GitHub Actions OIDC federation to assume a narrowly scoped AWS IAM role instead of storing long-lived AWS access keys. Protect production applies with an approval gate.

## What this project demonstrates

- Infrastructure as Code using Terraform.
- Environment-specific configuration using workspaces and local values.
- Reusable module composition for EC2, S3, and DynamoDB.
- Parameterized resource counts and EC2 instance types.
- The Terraform workflow: init, format, validate, plan, apply, inspect, and destroy.
- Awareness of state management, portability, IAM permissions, and safe infrastructure changes.

## Author

**Pranav Pawar** · [GitHub](https://github.com/pranavspawar)

---

*This README documents the repository configuration and distinguishes configured resource targets from resources actually deployed in an AWS account. Review the Terraform files and execution plan before provisioning infrastructure.*
