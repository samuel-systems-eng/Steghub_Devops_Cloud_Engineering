# Project 17 RDS subnet group
resource "aws_db_subnet_group" "project17_db_subnet_group" {
  name = "project17-db-subnet-group"

  subnet_ids = [
    var.private_subnet_ids[2],
    var.private_subnet_ids[3]
  ]

  tags = merge(var.tags, {
    Name = "Project17-RDS-Subnet-Group"
  })
}

# Project 17 MySQL RDS instance
resource "aws_db_instance" "project17_rds" {
  allocated_storage = 50
  storage_type      = "gp3"
  engine            = "mysql"
  engine_version    = "8.0.46"
  instance_class    = "db.t3.small"

  db_name  = "project17db"
  username = var.master_username

  manage_master_user_password = true

  parameter_group_name   = "default.mysql8.0"
  db_subnet_group_name   = aws_db_subnet_group.project17_db_subnet_group.name
  skip_final_snapshot    = true
  vpc_security_group_ids = [var.datalayer_sg_id]
  multi_az               = true

  tags = merge(var.tags, {
    Name = "Project17-RDS"
  })
}
