# 🚀 AWS Infrastructure with Terraform – Custom VPC & EC2

**Infrastructure as Code project that provisions a custom AWS network and an EC2 instance using Terraform. The configuration creates a VPC, subnet, Internet Gateway, route table, security group, SSH key pair, and Ubuntu-based EC2 instance in the AWS Mumbai region.**

![Terraform](https://img.shields.io/badge/IaC-Terraform-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900?logo=amazonaws&logoColor=white)
![VPC](https://img.shields.io/badge/Networking-Amazon_VPC-8C4FFF?logo=amazonaws&logoColor=white)
![EC2](https://img.shields.io/badge/Compute-Amazon_EC2-FF9900?logo=amazonec2&logoColor=white)
![Ubuntu](https://img.shields.io/badge/OS-Ubuntu_22.04-E95420?logo=ubuntu&logoColor=white)
![Region](https://img.shields.io/badge/Region-ap--south--1-232F3E?logo=amazonaws&logoColor=white)

---

## ✨ Project Highlights

- 🌐 **Custom VPC:** Creates an isolated VPC with CIDR range `10.0.0.0/16`, instead of relying on the default VPC.
- 🧩 **Subnet Networking:** Creates a subnet with CIDR range `10.0.1.0/24`.
- 🌍 **Internet Gateway:** Attaches an Internet Gateway to the custom VPC.
- 🛣️ **Route Table:** Configures a default route (`0.0.0.0/0`) through the Internet Gateway and associates it with the subnet.
- 🔐 **Security Group:** Defines inbound SSH and HTTP rules and allows outbound IPv4 traffic.
- 🔑 **SSH Key Pair:** Registers an AWS key pair using a local public key file.
- 🖥️ **EC2 Provisioning:** Defines a `t3.micro` EC2 instance using the latest matching Ubuntu 22.04 LTS AMI from Canonical.
- ⚙️ **Infrastructure as Code:** Uses Terraform resources and data sources to describe AWS infrastructure declaratively.

> **Security note:** The current SSH and HTTP ingress rules allow traffic from `0.0.0.0/0`. Restrict these CIDR ranges to trusted IP addresses before using this configuration beyond a temporary learning lab. The configuration also references a local public key file named `deployer-key.pub`; keep the corresponding private key secure and never commit it.

---

## 🏗️ Architecture

![AWS custom VPC and EC2 architecture](docs/terraform-vpc-ec2-architecture.svg)

The diagram source is available at [`docs/terraform-vpc-ec2-architecture.mmd`](docs/terraform-vpc-ec2-architecture.mmd).

### 🌐 Network flow

1. Terraform creates a custom VPC.
2. An Internet Gateway is attached to the VPC.
3. A subnet is created inside the VPC.
4. A route table sends the default route to the Internet Gateway.
5. The route table is associated with the subnet.
6. A security group defines the instance's inbound and outbound traffic rules.
7. An EC2 instance is configured in the subnet and associated with the security group.

---

## 🛠️ Technology Stack

| 🔧 Area | 🚀 Technology |
|---|---|
| Infrastructure as Code | Terraform |
| Cloud Provider | Amazon Web Services (AWS) |
| Networking | Amazon VPC, Subnet, Internet Gateway, Route Table |
| Compute | Amazon EC2 |
| Network Security | EC2 Security Group |
| Machine Image | Ubuntu Server 22.04 LTS |
| SSH Access | AWS Key Pair |
| AWS Region | `ap-south-1` (Mumbai) |

**Provider constraint:** AWS provider `6.68.0`.

---

## 📋 Infrastructure Configuration

| Resource | Configuration |
|---|---|
| VPC CIDR | `10.0.0.0/16` |
| Subnet CIDR | `10.0.1.0/24` |
| Internet Gateway | Attached to the custom VPC |
| Route | `0.0.0.0/0` → Internet Gateway |
| SSH ingress | TCP `22` from `0.0.0.0/0` (restrict for real use) |
| HTTP ingress | TCP `80` from `0.0.0.0/0` (restrict for real use) |
| Egress | All IPv4 traffic |
| EC2 instance type | `t3.micro` |
| AMI | Latest matching Canonical Ubuntu 22.04 LTS image |
| AWS region | `ap-south-1` |

**Important:** The route table provides a route to the Internet Gateway, but the Terraform configuration does not explicitly set `map_public_ip_on_launch` on the subnet or `associate_public_ip_address` on the EC2 instance. Verify public IP assignment and connectivity separately if internet access is required.

---

## 📁 Repository Structure

```text
Terraform/
├── ec2-vpc.tf
├── terraform.tf
├── README.MD
└── docs/
    ├── terraform-vpc-ec2-architecture.svg
    └── terraform-vpc-ec2-architecture.mmd
```

The configuration references `deployer-key.pub` in the same directory as `ec2-vpc.tf`. Provide that public key locally before running Terraform. Do not commit the private key.

---

## 🚀 Getting Started

### 📋 Prerequisites

- Terraform CLI
- AWS CLI
- An AWS account with permissions to manage VPC, subnet, Internet Gateway, route table, security groups, key pairs, and EC2 resources
- AWS credentials configured using a profile, environment variables, or another supported credential provider
- A local SSH public key file named `deployer-key.pub` beside `ec2-vpc.tf`

Check your setup:

```bash
terraform version
aws --version
aws sts get-caller-identity
```

### ⚙️ Initialize and Validate

Run from the directory containing `ec2-vpc.tf` and `terraform.tf`:

```bash
terraform init
terraform fmt -recursive
terraform validate
```

### 🔍 Review and Provision

```bash
# Review the proposed infrastructure changes
terraform plan

# Apply only after checking the plan and AWS account/region
terraform apply

# Inspect Terraform-managed resources
terraform state list
```

### 🧹 Clean Up

Review the resources that Terraform plans to remove, then destroy the lab when it is no longer needed:

```bash
terraform plan -destroy
terraform destroy
```

---

## 🔐 Security & Improvement Recommendations

- **Restrict SSH:** Replace `0.0.0.0/0` on TCP port 22 with your trusted public IP in CIDR notation.
- **Review HTTP exposure:** Allow port 80 only when the workload needs it.
- **Protect SSH keys:** Keep private keys outside Git and apply restrictive filesystem permissions.
- **Public IP configuration:** Explicitly configure public IP assignment only if required, and validate the subnet and routing design.
- **State protection:** Terraform state can contain sensitive infrastructure details. Store it securely and never commit state files or backups.
- **Resource naming and tags:** Use consistent `Name` tag capitalization and add environment/owner tags where useful.
- **Least privilege:** Use an IAM identity scoped to the resources needed for this project.

---

## 💡 What This Project Demonstrates

- 🏗️ Provisioning AWS infrastructure through Terraform.
- 🌐 Building a custom VPC instead of using the default VPC.
- 🛣️ Configuring subnet routing through an Internet Gateway.
- 🔐 Applying network access rules with security groups.
- 🔑 Configuring an EC2 key pair for SSH authentication.
- 🖥️ Selecting an Ubuntu AMI dynamically with a Terraform data source.
- 🔍 Following the Terraform workflow: initialize, validate, plan, apply, inspect, and destroy.

---

## 👨‍💻 Author

**Pranav Pawar**

[![GitHub](https://img.shields.io/badge/GitHub-pranavspawar-181717?logo=github&logoColor=white)](https://github.com/pranavspawar)

**Terraform | AWS | VPC | EC2 | Infrastructure as Code**

---

*This README documents the Terraform configuration in this branch. It does not claim that the infrastructure is currently deployed or publicly reachable. Always inspect the Terraform plan and review security rules before applying changes.*
