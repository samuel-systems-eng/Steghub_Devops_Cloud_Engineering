locals {
  # External Application Load Balancer ingress rules
  ext_alb_ingress_rules = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  # Bastion Host ingress rules
  bastion_ingress_rules = [
    {
      description = "SSH"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.trusted_admin_cidr]
    }
  ]

  # Nginx ingress rules
  nginx_ingress_rules = [
    {
      description     = "HTTPS from External ALB"
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [aws_security_group.ext-alb-sg.id]
    },
    {
      description     = "SSH from Bastion"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    }
  ]

  # Internal ALB ingress rules
  int_alb_ingress_rules = [
    {
      description     = "HTTPS from Nginx"
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [aws_security_group.nginx-sg.id]
    }
  ]

  # Webserver ingress rules
  webservers_ingress_rules = [
    {
      description     = "HTTPS from Internal ALB"
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [aws_security_group.int-alb-sg.id]
    },
    {
      description     = "SSH from Bastion"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    }
  ]

  # Data-layer ingress rules
  datalayer_ingress_rules = [
    {
      description     = "NFS from Webservers"
      from_port       = 2049
      to_port         = 2049
      protocol        = "tcp"
      security_groups = [aws_security_group.webserver-sg.id]
    },
    {
      description     = "MySQL from Bastion"
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    },
    {
      description     = "MySQL from Webservers"
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = [aws_security_group.webserver-sg.id]
    }
  ]

  # Shared outbound rule for all six security groups
  egress_rule = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}
