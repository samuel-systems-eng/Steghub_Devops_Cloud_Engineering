provider "aws" {
  region = var.region
}

data "aws_availability_zones" "available" {
  state = "available"
}

module "networking" {
  source = "./modules/networking"

  availability_zones                  = data.aws_availability_zones.available.names
  vpc_cidr                            = var.vpc_cidr
  enable_dns_support                  = var.enable_dns_support
  enable_dns_hostnames                = var.enable_dns_hostnames
  preferred_number_of_public_subnets  = var.preferred_number_of_public_subnets
  preferred_number_of_private_subnets = var.preferred_number_of_private_subnets
  tags                                = var.tags
  name                                = var.name
}

module "security" {
  source = "./modules/security"

  vpc_id             = module.networking.vpc_id
  trusted_admin_cidr = var.trusted_admin_cidr
  tags               = var.tags
}


module "alb" {
  source = "./modules/alb"

  ext_alb_sg_id = module.security.ext_alb_sg_id
  int_alb_sg_id = module.security.int_alb_sg_id

  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids

  vpc_id          = module.networking.vpc_id
  certificate_arn = aws_acm_certificate_validation.project17.certificate_arn

  tags = var.tags
}

module "efs" {
  source = "./modules/efs"

  private_subnet_ids = module.networking.private_subnet_ids
  datalayer_sg_id    = module.security.datalayer_sg_id
  tags               = var.tags
}

module "rds" {
  source = "./modules/rds"

  private_subnet_ids = module.networking.private_subnet_ids
  datalayer_sg_id    = module.security.datalayer_sg_id
  master_username    = var.master_username
  tags               = var.tags
}

module "compute" {
  source = "./modules/compute"

  ami_id  = local.ami
  keypair = var.keypair
  region  = var.region
  tags    = var.tags

  # Security group IDs
  bastion_sg_id   = module.security.bastion_sg_id
  nginx_sg_id     = module.security.nginx_sg_id
  webserver_sg_id = module.security.webserver_sg_id

  # Load balancer details
  internal_alb_dns_name      = module.alb.internal_alb_dns_name
  nginx_target_group_arn     = module.alb.nginx_target_group_arn
  wordpress_target_group_arn = module.alb.wordpress_target_group_arn
  tooling_target_group_arn   = module.alb.tooling_target_group_arn

  # Subnet IDs
  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids

  # RDS details
  db_address             = module.rds.db_address
  db_name                = module.rds.db_name
  master_user_secret_arn = module.rds.master_user_secret_arn

  # EFS details
  efs_file_system_id        = module.efs.file_system_id
  wordpress_access_point_id = module.efs.wordpress_access_point_id
  tooling_access_point_id   = module.efs.tooling_access_point_id

  depends_on = [module.efs]
}
