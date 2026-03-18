terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "three-tier-app/prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
