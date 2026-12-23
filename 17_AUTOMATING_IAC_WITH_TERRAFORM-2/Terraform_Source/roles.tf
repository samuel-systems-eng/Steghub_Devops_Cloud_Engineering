# Create an IAM role for EC2 instances
resource "aws_iam_role" "ec2_instance_role" {
  name = "ec2_instance_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "aws assume role"
    },
  )
}

# Create an IAM policy for the EC2 role
resource "aws_iam_policy" "policy" {
  name        = "ec2_instance_policy"
  description = "A test policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ec2:Describe*",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "aws assume policy"
    },
  )
}

# Attach the IAM policy to the EC2 role
resource "aws_iam_role_policy_attachment" "test-attach" {
  role       = aws_iam_role.ec2_instance_role.name
  policy_arn = aws_iam_policy.policy.arn
}

# Create an EC2 instance profile and associate the IAM role
resource "aws_iam_instance_profile" "ip" {
  name = "aws_instance_profile_test"
  role = aws_iam_role.ec2_instance_role.name
}
# Create a dedicated IAM role for application EC2 instances
resource "aws_iam_role" "application_instance_role" {
  name = "project17-application-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "project17-application-instance-role"
    }
  )
}

# Create an instance profile for WordPress and Tooling
resource "aws_iam_instance_profile" "application_ip" {
  name = "project17-application-instance-profile"
  role = aws_iam_role.application_instance_role.name
}

# Allow application EC2 instances to retrieve only the Project 17 RDS secret.
resource "aws_iam_policy" "application_secrets_policy" {
  name        = "project17-application-secrets-policy"
  description = "Allow application instances to retrieve the Project 17 RDS master secret"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = aws_db_instance.project17_rds.master_user_secret[0].secret_arn
      }
    ]
  })

  tags = merge(var.tags, {
    Name = "project17-application-secrets-policy"
  })
}

# Attach the restricted Secrets Manager policy to the application role.
resource "aws_iam_role_policy_attachment" "application_secrets_policy_attachment" {
  role       = aws_iam_role.application_instance_role.name
  policy_arn = aws_iam_policy.application_secrets_policy.arn
}
