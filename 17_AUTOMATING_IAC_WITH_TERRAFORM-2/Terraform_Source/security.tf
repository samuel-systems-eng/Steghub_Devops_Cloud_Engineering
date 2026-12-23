# Create a security group for the external Application Load Balancer
resource "aws_security_group" "ext-alb-sg" {
  name        = "ext-alb-sg"
  vpc_id      = aws_vpc.main.id
  description = "Allow public HTTP and HTTPS traffic to the external ALB"

  # Allow inbound HTTP traffic
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow inbound HTTPS traffic
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "ext-alb-sg"
    },
  )
}

# Create a security group for the bastion host
resource "aws_security_group" "bastion_sg" {
  name        = "bastion-sg"
  vpc_id      = aws_vpc.main.id
  description = "Allow SSH connections to the bastion host"

  # Allow inbound SSH traffic
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.trusted_admin_cidr]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "Bastion-SG"
    },
  )
}

# Create a security group for the Nginx reverse proxy
resource "aws_security_group" "nginx-sg" {
  name        = "nginx-sg"
  vpc_id      = aws_vpc.main.id
  description = "Allow HTTPS from the external ALB and SSH from the bastion"

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "nginx-SG"
    },
  )
}

# Allow HTTPS traffic from the external ALB to Nginx
resource "aws_security_group_rule" "inbound-nginx-https" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ext-alb-sg.id
  security_group_id        = aws_security_group.nginx-sg.id
}

# Allow SSH traffic from the bastion to Nginx
resource "aws_security_group_rule" "inbound-bastion-ssh" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.bastion_sg.id
  security_group_id        = aws_security_group.nginx-sg.id
}

# Create a security group for the internal Application Load Balancer
resource "aws_security_group" "int-alb-sg" {
  name        = "int-alb-sg"
  vpc_id      = aws_vpc.main.id
  description = "Allow HTTPS traffic from the Nginx reverse proxy"

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "int-alb-sg"
    },
  )
}

# Allow HTTPS traffic from Nginx to the internal ALB
resource "aws_security_group_rule" "inbound-ialb-https" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.nginx-sg.id
  security_group_id        = aws_security_group.int-alb-sg.id
}

# Create a security group for the webservers
resource "aws_security_group" "webserver-sg" {
  name        = "webserver-sg"
  vpc_id      = aws_vpc.main.id
  description = "Allow HTTPS from the internal ALB and SSH from the bastion"

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "webserver-sg"
    },
  )
}

# Allow HTTPS traffic from the internal ALB to webservers
resource "aws_security_group_rule" "inbound-web-https" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.int-alb-sg.id
  security_group_id        = aws_security_group.webserver-sg.id
}

# Allow SSH traffic from the bastion to webservers
resource "aws_security_group_rule" "inbound-web-ssh" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.bastion_sg.id
  security_group_id        = aws_security_group.webserver-sg.id
}

# Create a security group for the data layer
resource "aws_security_group" "datalayer-sg" {
  name        = "datalayer-sg"
  vpc_id      = aws_vpc.main.id
  description = "Allow NFS and MySQL traffic from authorised application and administration hosts"

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "datalayer-sg"
    },
  )
}

# Allow NFS traffic from webservers
resource "aws_security_group_rule" "inbound-nfs-port" {
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.webserver-sg.id
  security_group_id        = aws_security_group.datalayer-sg.id
}

# Allow MySQL traffic from the bastion host
resource "aws_security_group_rule" "inbound-mysql-bastion" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.bastion_sg.id
  security_group_id        = aws_security_group.datalayer-sg.id
}

# Allow MySQL traffic from webservers
resource "aws_security_group_rule" "inbound-mysql-webserver" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.webserver-sg.id
  security_group_id        = aws_security_group.datalayer-sg.id
}
