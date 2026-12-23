# Retrieve the AWS account ID automatically
data "aws_caller_identity" "current" {}

# KMS key for Project 17 EFS encryption
resource "aws_kms_key" "project17_kms" {
  description = "KMS key for Project 17 EFS encryption"

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "project17-kms-key-policy"

    Statement = [
      {
        Sid    = "EnableIAMUserPermissions"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }

        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })

  tags = merge(var.tags, {
    Name = "Project17-KMS"
  })
}

# KMS alias
resource "aws_kms_alias" "project17_alias" {
  name          = "alias/project17-kms"
  target_key_id = aws_kms_key.project17_kms.key_id
}

# Encrypted EFS file system
resource "aws_efs_file_system" "project17_efs" {
  encrypted  = true
  kms_key_id = aws_kms_key.project17_kms.arn

  tags = merge(var.tags, {
    Name = "Project17-EFS"
  })
}

# First EFS mount target: private subnet 2
resource "aws_efs_mount_target" "project17_subnet_1" {
  file_system_id  = aws_efs_file_system.project17_efs.id
  subnet_id       = aws_subnet.private[2].id
  security_groups = [aws_security_group.datalayer-sg.id]
}

# Second EFS mount target: private subnet 3
resource "aws_efs_mount_target" "project17_subnet_2" {
  file_system_id  = aws_efs_file_system.project17_efs.id
  subnet_id       = aws_subnet.private[3].id
  security_groups = [aws_security_group.datalayer-sg.id]
}

# WordPress EFS access point
resource "aws_efs_access_point" "project17_wordpress" {
  file_system_id = aws_efs_file_system.project17_efs.id

  posix_user {
    gid = 33
    uid = 33
  }

  root_directory {
    path = "/wordpress"

    creation_info {
      owner_gid   = 33
      owner_uid   = 33
      permissions = "0755"
    }
  }

  tags = merge(var.tags, {
    Name = "Project17-WordPress-EFS-Access-Point"
  })
}

# Tooling EFS access point
resource "aws_efs_access_point" "project17_tooling" {
  file_system_id = aws_efs_file_system.project17_efs.id

  posix_user {
    gid = 0
    uid = 0
  }

  root_directory {
    path = "/tooling"

    creation_info {
      owner_gid   = 0
      owner_uid   = 0
      permissions = "0755"
    }
  }

  tags = merge(var.tags, {
    Name = "Project17-Tooling-EFS-Access-Point"
  })
}
