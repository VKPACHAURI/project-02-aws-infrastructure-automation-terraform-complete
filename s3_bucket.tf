# creating s3 bucket for the backend 

resource "aws_s3_bucket" "terraform_state" {
  bucket = "vishesh-terraform-state-bucket-2026"

  tags = {
    Name = "terraform-state-bucket"
  }
}

