# ------------------------------------------------------------------------------
# Development Environment - Remote State Configuration
# S3 backend with DynamoDB state locking
# ------------------------------------------------------------------------------

terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "three-tier-app/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
