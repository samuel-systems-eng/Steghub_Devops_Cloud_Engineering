# Create a security group for the external Application Load Balancer
resource "aws_security_group" "ext-alb-sg" {
  name        = "ext-alb-sg"
  vpc_id      = var.vpc_id
  description = "Allow public HTTP and HTTPS traffic to the external ALB"

  # Dynamically create inbound rules
  dynamic "ingress" {
    for_each = local.ext_alb_ingress_rules

    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
    }
  }

  # Dynamically create outbound rules
  dynamic "egress" {
    for_each = local.egress_rule

    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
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
  vpc_id      = var.vpc_id
  description = "Allow SSH connections to the bastion host"

  # Dynamically create inbound rules
  dynamic "ingress" {
    for_each = local.bastion_ingress_rules

    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
    }
  }

  # Dynamically create outbound rules
  dynamic "egress" {
    for_each = local.egress_rule

    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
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
  vpc_id      = var.vpc_id
  description = "Allow HTTPS from the external ALB and SSH from the bastion"

  # Dynamically create inbound rules
  dynamic "ingress" {
    for_each = local.nginx_ingress_rules

    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
    }
  }

  # Dynamically create outbound rules
  dynamic "egress" {
    for_each = local.egress_rule

    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "nginx-SG"
    },
  )
}

# Create a security group for the internal Application Load Balancer
resource "aws_security_group" "int-alb-sg" {
  name        = "int-alb-sg"
  vpc_id      = var.vpc_id
  description = "Allow HTTPS traffic from the Nginx reverse proxy"

  # Dynamically create inbound rules
  dynamic "ingress" {
    for_each = local.int_alb_ingress_rules

    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
    }
  }

  # Dynamically create outbound rules
  dynamic "egress" {
    for_each = local.egress_rule

    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "int-alb-sg"
    },
  )
}

# Create a security group for the webservers
resource "aws_security_group" "webserver-sg" {
  name        = "webserver-sg"
  vpc_id      = var.vpc_id
  description = "Allow HTTPS from the internal ALB and SSH from the bastion"

  # Dynamically create inbound rules
  dynamic "ingress" {
    for_each = local.webservers_ingress_rules

    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
    }
  }

  # Dynamically create outbound rules
  dynamic "egress" {
    for_each = local.egress_rule

    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "webserver-sg"
    },
  )
}

# Create a security group for the data layer
resource "aws_security_group" "datalayer-sg" {
  name        = "datalayer-sg"
  vpc_id      = var.vpc_id
  description = "Allow NFS and MySQL traffic from authorised application and administration hosts"

  # Dynamically create inbound rules
  dynamic "ingress" {
    for_each = local.datalayer_ingress_rules

    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
    }
  }

  # Dynamically create outbound rules
  dynamic "egress" {
    for_each = local.egress_rule

    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
  }

  # Apply common project tags
  tags = merge(
    var.tags,
    {
      Name = "datalayer-sg"
    },
  )
}
