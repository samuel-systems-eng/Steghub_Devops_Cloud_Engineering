# Project 18 - Terraform Infrastructure Refactoring

## Overview

Terraform source code for StegHub Project 18. This project refactors the
infrastructure into reusable modules, implements dynamic security group
rules, selects regional AMIs and uses an S3 remote backend.

## Directory structure

- Root: provider configuration, variables, locals, certificates and module calls.
- modules/networking: VPC, subnets, gateways and routing.
- modules/security: security groups and dynamic rules.
- modules/alb: load balancers, listeners and target groups.
- modules/efs: encrypted EFS, mount targets and access points.
- modules/rds: RDS database and subnet group.
- modules/compute: launch templates, Auto Scaling Groups, IAM and application scripts.

## Prerequisites

- Terraform CLI and AWS CLI
- AWS account with appropriate permissions and configured credentials
- EC2 key pair
- Registered domain and DNS configuration

## Configuration

1. Review variables.tf.
2. Copy terraform.tfvars.example to terraform.tfvars.
3. Replace example values with your own environment-specific settings.
4. Configure backend.tf.example with your own S3 bucket and locking mechanism.
5. Save the configured backend file as backend.tf.

Never publish credentials, populated tfvars files or Terraform state.

## Initialise and validate

Run these commands from the Terraform_Source directory:

    terraform init
    terraform fmt -check -recursive
    terraform validate
    terraform plan

Review the plan before applying.

## Cost and cleanup

Deployment in AWS can incur charges. When testing is complete, destroy
the resources you created:

    terraform destroy

This source code is provided for learning and assessment purposes.
