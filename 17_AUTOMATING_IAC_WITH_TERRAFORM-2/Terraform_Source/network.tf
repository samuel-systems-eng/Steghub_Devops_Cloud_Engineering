# Create the main VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames

  tags = merge(
    var.tags,
    {
      Name = "Main-VPC"
    }
  )
}

# Create public subnets
resource "aws_subnet" "public" {
  count = var.preferred_number_of_public_subnets == null ? length(data.aws_availability_zones.available.names) : var.preferred_number_of_public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  map_public_ip_on_launch = true

  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = merge(
    var.tags,
    {
      Name = format("PublicSubnet-%s", count.index)
    }
  )
}

# Create private subnets
resource "aws_subnet" "private" {
  count = var.preferred_number_of_private_subnets == null ? 2 * min(length(toset(data.aws_availability_zones.available.names)), 2) : var.preferred_number_of_private_subnets
  # for null fallback, this produces four subnets when at least two AZs are available.

  vpc_id                  = aws_vpc.main.id
  map_public_ip_on_launch = false
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index + length(aws_subnet.public))

  availability_zone = element(data.aws_availability_zones.available.names, count.index % 2)

  tags = merge(
    var.tags,
    {
      Name = format("PrivateSubnet-%s", count.index)
    }
  )
}
