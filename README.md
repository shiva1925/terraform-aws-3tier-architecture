# 🏗️ Terraform AWS 3-Tier Architecture

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-blue.svg)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Cloud-orange.svg)](https://aws.amazon.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![CI](https://img.shields.io/badge/CI-GitHub%20Actions-green.svg)](./.github/workflows/terraform.yml)

Production-grade, enterprise-level **3-tier architecture** on AWS, fully automated with Terraform. Designed with modularity, security, high availability, and cost optimization in mind.

---

## 🏛️ Architecture

```mermaid
flowchart TB
    subgraph Internet
        User[("👤 Users")]
    end

    subgraph AWS["☁️ AWS Cloud"]
        subgraph VPC["VPC (10.0.0.0/16)"]
            subgraph Public["Public Subnets (3 AZs)"]
                ALB_EXT["🌐 External ALB"]
                NAT["NAT Gateways"]
            end

            subgraph Private_Web["Private Subnets - Web Tier (3 AZs)"]
                ASG_WEB["⚡ Auto Scaling Group\nWeb Servers"]
            end

            subgraph Private_App["Private Subnets - App Tier (3 AZs)"]
                ALB_INT["🔒 Internal ALB"]
                ASG_APP["⚡ Auto Scaling Group\nApp Servers"]
            end

            subgraph Private_DB["Private Subnets - DB Tier (3 AZs)"]
                RDS[("🗄️ RDS Multi-AZ\nPostgreSQL")]
            end
        end

        S3["📦 S3 Buckets\nStatic Assets / Logs"]
        CW["📊 CloudWatch\nMonitoring & Alarms"]
        SNS["📧 SNS\nNotifications"]
        IAM["🔑 IAM\nRoles & Policies"]
    end

    User -->|HTTPS| ALB_EXT
    ALB_EXT --> ASG_WEB
    ASG_WEB --> ALB_INT
    ALB_INT --> ASG_APP
    ASG_APP --> RDS
    ASG_WEB --> S3
    ASG_APP --> S3
    CW --> SNS
    ASG_WEB -.->|Logs| CW
    ASG_APP -.->|Logs| CW
    RDS -.->|Metrics| CW
```

---

## ✨ Features

| Category | Details |
|---|---|
| **Networking** | Multi-AZ VPC, public/private subnets, NAT Gateways, VPC Flow Logs |
| **Compute** | Auto Scaling Groups with launch templates, target tracking scaling policies |
| **Load Balancing** | External ALB (web), Internal ALB (app), health checks, HTTPS redirect |
| **Database** | RDS PostgreSQL Multi-AZ, encrypted at rest, automated backups, Performance Insights |
| **Security** | Least-privilege IAM, layered security groups, KMS encryption, no public DB access |
| **Monitoring** | CloudWatch dashboards, CPU/error alarms, SNS notifications, centralized logging |
| **Storage** | S3 with versioning, lifecycle rules, access logging, public access block |
| **CI/CD** | GitHub Actions — fmt, validate, plan on PR; apply on merge with manual approval |
| **Environments** | Separate dev / staging / prod with environment-appropriate sizing |

---

## 📁 Project Structure

```
terraform-aws-3tier-architecture/
├── modules/
│   ├── vpc/                    # VPC, subnets, NAT, IGW, flow logs
│   ├── security-groups/        # Layered security groups per tier
│   ├── alb/                    # External & internal load balancers
│   ├── compute/                # Launch templates & auto scaling groups
│   ├── rds/                    # RDS PostgreSQL Multi-AZ
│   ├── iam/                    # Roles, policies, instance profiles
│   ├── s3/                     # Buckets for assets, logs, state
│   └── cloudwatch/             # Dashboards, alarms, log groups, SNS
├── environments/
│   ├── dev/                    # Development environment
│   ├── staging/                # Staging environment
│   └── prod/                   # Production environment
├── .github/workflows/          # CI/CD pipeline
├── README.md
├── CONTRIBUTING.md
├── LICENSE
└── .pre-commit-config.yaml
```

---

## 🚀 Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.6
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- An S3 bucket and DynamoDB table for remote state (see below)

### 1. Bootstrap Remote State

```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket my-terraform-state-bucket \
  --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

### 2. Configure Environment

```bash
cd environments/dev

# Update terraform.tfvars with your values
# Update backend.tf with your S3 bucket name
```

### 3. Deploy

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### 4. Destroy

```bash
terraform destroy
```

---

## 🌍 Environments

| Environment | Instance Size | Multi-AZ DB | NAT Gateways | ASG Scale |
|---|---|---|---|---|
| **dev** | `t3.micro` | No | 1 (cost saving) | 1-2 instances |
| **staging** | `t3.small` | Yes | 2 | 2-4 instances |
| **prod** | `t3.medium` | Yes | 3 (full HA) | 3-10 instances |

---

## 📊 Module Reference

| Module | Description | Key Resources |
|---|---|---|
| `vpc` | Network foundation | VPC, Subnets, IGW, NAT, Route Tables, Flow Logs |
| `security-groups` | Network access control | Security Groups for ALB, Web, App, DB, Bastion |
| `alb` | Traffic distribution | ALB, Target Groups, Listeners, Access Logs |
| `compute` | Application servers | Launch Templates, ASG, Scaling Policies |
| `rds` | Managed database | RDS Instance, Subnet Group, Parameter Group |
| `iam` | Access management | IAM Roles, Policies, Instance Profiles |
| `s3` | Object storage | S3 Buckets, Lifecycle Rules, Bucket Policies |
| `cloudwatch` | Observability | Log Groups, Alarms, Dashboards, SNS Topics |

---

## 💰 Cost Estimation (dev environment)

| Resource | Approximate Monthly Cost |
|---|---|
| EC2 (2x t3.micro) | ~$15 |
| RDS (db.t3.micro) | ~$15 |
| NAT Gateway (1x) | ~$32 |
| ALB (2x) | ~$32 |
| S3 + CloudWatch | ~$5 |
| **Total** | **~$99/month** |

> **Note:** Costs vary by region and usage. Use [AWS Pricing Calculator](https://calculator.aws/) for accurate estimates.

---

## 🔐 Security Best Practices Implemented

- ✅ No public access to application or database tiers
- ✅ Security groups follow least-privilege (tier-to-tier only)
- ✅ RDS encrypted at rest with AWS KMS
- ✅ S3 buckets block all public access
- ✅ VPC Flow Logs enabled for network auditing
- ✅ IAM roles use least-privilege policies
- ✅ Remote state encrypted with S3 server-side encryption
- ✅ State locking via DynamoDB prevents concurrent modifications

---

## 🤝 Contributing

Please read [CONTRIBUTING.md](./CONTRIBUTING.md) for guidelines on how to contribute to this project.

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](./LICENSE) file for details.
