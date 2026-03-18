# Contributing to Terraform AWS 3-Tier Architecture

Thank you for your interest in contributing! This document provides guidelines and best practices for contributing to this project.

## 🔧 Development Setup

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.6
- [pre-commit](https://pre-commit.com/) for git hooks
- [terraform-docs](https://terraform-docs.io/) for documentation generation
- [tflint](https://github.com/terraform-linters/tflint) for linting
- [checkov](https://www.checkov.io/) for security scanning

### Getting Started

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/terraform-aws-3tier-architecture.git
cd terraform-aws-3tier-architecture

# Install pre-commit hooks
pre-commit install
```

## 📋 Contribution Workflow

1. **Fork** the repository
2. Create a **feature branch** from `main`: `git checkout -b feature/my-feature`
3. **Make changes** following the conventions below
4. **Test** your changes:
   ```bash
   cd environments/dev
   terraform init -backend=false
   terraform validate
   terraform fmt -check -recursive ../../
   ```
5. **Commit** with a descriptive message
6. **Push** your branch and open a **Pull Request**

## 📐 Conventions

### File Naming
- `main.tf` — Primary resource definitions
- `variables.tf` — Input variable declarations
- `outputs.tf` — Output value declarations
- `versions.tf` — Provider and Terraform version constraints
- `locals.tf` — Local value definitions (if needed)
- `data.tf` — Data source definitions (if needed)

### Coding Style
- Run `terraform fmt -recursive` before committing
- Use `snake_case` for all resource names and variables
- Add `description` to all variables and outputs
- Use `type` constraints on all variables
- Add meaningful `tags` to all resources
- Group related resources with comments

### Module Guidelines
- Each module should be self-contained and reusable
- All modules must have `variables.tf`, `outputs.tf`, and `main.tf`
- Use sensible defaults where appropriate
- Document all variables and outputs

### Commit Messages
Follow [Conventional Commits](https://www.conventionalcommits.org/):
```
feat: add CloudFront distribution module
fix: correct security group egress rules
docs: update README with cost estimates
refactor: simplify VPC subnet calculations
```

## 🔒 Security

- Never commit AWS credentials or secrets
- Use variables for sensitive values
- Mark sensitive outputs with `sensitive = true`
- Follow least-privilege for IAM policies
- Run `checkov` before submitting PRs

## 📝 Pull Request Checklist

- [ ] Code follows the project conventions
- [ ] `terraform fmt` passes
- [ ] `terraform validate` passes
- [ ] Variables and outputs have descriptions
- [ ] Resources have appropriate tags
- [ ] README updated if adding new features
- [ ] No hardcoded values (use variables)

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.
