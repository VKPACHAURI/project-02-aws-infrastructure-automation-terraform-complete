terraform {
  backend "s3" {
    bucket         = "vishesh-terraform-state-bucket-2026"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}