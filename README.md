# AWS Infrastructure Automation using Terraform

## Project Overview

This project demonstrates Infrastructure as Code (IaC) using Terraform to automate AWS infrastructure provisioning. The solution includes remote state management using Amazon S3 and state locking using DynamoDB to support team collaboration and prevent infrastructure conflicts.

## Architecture

Terraform → AWS Provider → AWS Resources

Remote State:

* Amazon S3 Bucket

State Locking:

* Amazon DynamoDB Table

Provisioned Resources:

* VPC
* Subnets
* Internet Gateway
* Route Tables
* Security Groups
* EC2 Instances

## Features

* Infrastructure as Code using Terraform
* AWS resource provisioning automation
* Remote state storage in Amazon S3
* State locking using DynamoDB
* Reusable and modular Terraform configuration
* Team collaboration support
* Infrastructure version control through GitHub

## Prerequisites

* AWS Account
* AWS CLI Installed
* Terraform Installed
* Git Installed
* Visual Studio Code

## Project Structure

```text
.
├── backend.tf
├── provider.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars
├── .gitignore
└── README.md
```

## Backend Configuration

Remote backend configuration:

```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket"
    key            = "terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-state-lock"
  }
}
```

## Initialize Terraform

```bash
terraform init -reconfigure
```

## Validate Configuration

```bash
terraform validate
```

## View Execution Plan

```bash
terraform plan
```

## Deploy Infrastructure

```bash
terraform apply
```

## View Outputs

```bash
terraform output
```

## Destroy Infrastructure

```bash
terraform destroy
```

## State Management

The Terraform state file is stored remotely in Amazon S3.

Benefits:

* Centralized state management
* Team collaboration
* Versioning support
* Disaster recovery

## State Locking

DynamoDB is used to prevent concurrent Terraform operations.

Benefits:

* Prevents state corruption
* Avoids simultaneous modifications
* Ensures infrastructure consistency

## Skills Demonstrated

* Terraform
* AWS
* Infrastructure as Code (IaC)
* Amazon S3
* DynamoDB
* VPC Networking
* EC2 Provisioning
* Remote State Management
* State Locking
* Git & GitHub
* DevOps Practices

## Learning Outcomes

Through this project, I learned:

* Terraform backend configuration
* Remote state management
* State locking implementation
* AWS infrastructure provisioning
* Infrastructure lifecycle management
* DevOps best practices

## Future Enhancements

* Terraform Modules
* Multi-Environment Deployment (Dev/QA/Prod)
* GitHub Actions CI/CD Pipeline
* Terraform Cloud Integration
* Security Scanning
* Automated Testing

## Author

Vishesh Pachauri

DevOps Engineer | AWS | Terraform | Kubernetes | Jenkins | Python Automation
