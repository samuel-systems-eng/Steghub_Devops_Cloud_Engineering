locals {
  # Regional AMI mapping
  ami_ids = {
    eu-north-1 = "ami-0c493332ee719c860"
  }

  # Select AMI based on the configured AWS region
  ami = lookup(local.ami_ids, var.region, null)
}
