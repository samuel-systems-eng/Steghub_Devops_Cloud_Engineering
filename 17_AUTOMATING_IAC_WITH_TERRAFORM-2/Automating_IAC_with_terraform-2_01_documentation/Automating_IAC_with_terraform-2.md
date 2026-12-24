# Automate Infrastructure With IaC using Terraform - 2

## Table of Contents

- [Section 1 - Original Implementation Project 17](#section-1---original-implementation-project-17)
- [Section 2 - Remediation (corrected) Implementation Project 17](#section-2---remediation-implementation-project-17)


## Section 1 - Original Implementation Project 17

## Overview
Two important introductory concepts to understand while working with terraform are `Networking` and `tagging`.

### Networking
1. Watch the following videos

**Eli the Computer Guy videos**
(a) [Introduction to Networking](https://www.youtube.com/watch?v=rL8RSFQG8do)
(b) [TCP/IP and Subnet Masking](https://www.youtube.com/watch?v=EkNq4TrHP_U)

If you would like to dive deeper into Networking domain, you can watch the entire playlist [here](https://www.youtube.com/playlist?list=PLF360ED1082F6F2A5)

2. Read the following articles

Read the following golden articles on Networking Terminology, Interfaces, Protocols, IP Address, Subnets, and CIDR Notation by Justin Ellingwood from Digital Ocean.

**Justin Ellingwood blog posts**
(a) [Networking Part 1](https://www.digitalocean.com/community/tutorials/an-introduction-to-networking-terminology-interfaces-and-protocols)
(b) [Networking Part 2](https://www.digitalocean.com/community/tutorials/understanding-ip-addresses-subnets-and-cidr-notation-for-networking#netmasks-and-subnets)

### Tagging
Tagging help in managing resources more efficiently.

- Resources are better organized in 'virtual' groups.
- They can be easily filtered and searched from console or programmatically.
- Billing team can easily generate reports and determine how much each part of infrastructure costs.(by department, by type, by environment, etc.)
- You can easily determine resources that are not being used and take actions accordingly.
- If there are different teams in the organisation using the same account, tagging can help differentiate who owns what resources.

Note: You can add multiple tags as a default set, for example:
```
tags = {
  Environment      = "production"
  Managed-By      = "Terraform"
  Billing-Account = "1234567890"
}
```
Tagging generally follows the format below:
```
tags = merge(
    var.tags,
    {
      Name = "Name of the resource"
    },
  )
```
The great thing about this is; anytime we need to make a change to the tags, we simply do that in one single place.

But, our key-value pairs are hard coded. So, go ahead and work out a fix for that. Simply create variables for each value and use `var.variable_name` as the value to each of the keys. Apply the same best practices for all other resources you are going to create.

**Network Architecture**

![Deployment architecture drawing](<../Automating_IAC_with_terraform-2_02_images/Deployment architecture drawing.png>)

This project continues from the previous project - [Automating IAC with Terraform - 1](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/blob/main/16_AUTOMATING_IAC_WITH_TERRAFORM-1/Automating_IAC_with_Terraform_documentation/Automating_IAC_with_Terraform-1.md)

### Automating IAC with Terraform-1 baseline

![project_16_local_baseline.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_01a_project_16_local_baseline.png)

![project_16_local_baseline](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_01b_project_16_local_baseline.png)

![project_16_local_baseline](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_01c_project_16_local_baseline.png)

![project_16_local_baseline](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_01d_project_16_two_public_subnets.png)

![project_16_local_baseline](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_01e_updated_variables.tf_file.png)

![project_16_local_baseline](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_01f_imported_keypair_into_eu-north-1.png)

## Networking
### Private subnets & best practices
Create 4 private subnets keeping in mind the following principles:
- Make sure you use variables or length() function to determine the number of AZs.
- Use variables and cidrsubnet() function to allocate vpc_cidr for subnets.
- Keep variables and resources in separate files for better code structure and readability.
- Tag all the resources you have created so far. Explore how to use `format()` and `count()` functions to automatically tag subnets with its respective number.

![declare__private_subnet_variable_count_and_tags](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_02a_declare__private_subnet_variable_count_and_tags.png)

![new_network.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_03a_new_network.tf_file.png)

![confirm_new_network.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_03b_confirm_new_network.tf_file.png)

![success_terraform_validate](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_03c_success_terraform_validate.png)

![networking_subnets](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_01_networking_subnets.png)

### Internet Gateways & format() function
Create an Internet Gateway in a separate Terraform file `internet_gateway.tf`
```
resource "aws_internet_gateway" "ig" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = format("%s-%s!", aws_vpc.main.id, "IG")
    }
  )
}
```
![new_internet_gateway.tf_file.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_04_new_internet_gateway.tf_file.png)

![networking_internet-gateway](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_02_networking_internet-gateway.png)

Notice that using `format()` function dynamically generates a unique name for this resource. The first part of the `%s` takes the interpolated value of `aws_vpc.main.id` while the second `%s` appends a literal string `IG` and finally an exclamation mark is added in the end.

If any of the resources being created is either using the `count function` or creating multiple resources using a loop, then a `key-value pair` that needs to be unique must be handled differently.

For example, each of our subnets should have a unique name in the tag section. `format()` dynamically generates a unique Name tag using the VPC ID and IG. Without the format() function, this would not be possible. The format is as follows:
```

tags = merge(
    var.tags,
    {
      Name = format("PrivateSubnet-%s", count.index)
    }
  )
  ```
With the format function, each private subnet's tag will look like this.
```
Name = PrvateSubnet-0
Name = PrvateSubnet-1
Name = PrvateSubnet-2
```
### NAT Gateways
**Create 1 NAT Gateways and 1 Elastic IP (EIP) addresses**
Now use similar approach to create the NAT Gateways in a new file called `natgateway.tf`.

**Note**: We need to create an Elastic IP for the NAT Gateway, and you can see the use of `depends_on` to indicate that the Internet Gateway resource must be available before this should be created.

Although Terraform does a good job to manage dependencies, in most cases, it is good to be explicit.

You can read more on dependencies [here](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on)
```
# Create an Elastic IP for the NAT Gateway
resource "aws_eip" "nat_eip" {
  domain     = "vpc"
  depends_on = [aws_internet_gateway.ig]

  tags = merge(
    var.tags,
    {
      Name = format("%s-EIP", var.name)
    },
  )
}

# Create a NAT Gateway
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = element(aws_subnet.public[*].id, 0)
  depends_on    = [aws_internet_gateway.ig]

  tags = merge(
    var.tags,
    {
      Name = format("%s-Nat", var.name)
    },
  )
}
```
Note that:
- The variable `name` has been declared in `variables.tf`
- Current AWS provider is version 6.75.0, where that argument `vpc = true` has been removed and replaced with `domain = "vpc"` as used above.

![new_natgateway.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_05_new_natgateway.tf_file.png)

![networking_elastic_ip_address](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_03a_networking_elastic_ip_address.png)

![networking_nat_gateway](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_03b_networking_nat_gateway.png)

### AWS routes
Create a file called `route_tables.tf` and use it to create routes for both public and private subnets.

Create the resources below and ensure they are properly tagged.

- aws_route_table
- aws_route
- aws_route_table_association
```
# Create the private route table
resource "aws_route_table" "private-rtb" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = format("%s-Private-Route-Table", var.name)
    },
  )
}

# Associate all private subnets with the private route table
resource "aws_route_table_association" "private-subnets-assoc" {
  count          = length(aws_subnet.private[*].id)
  subnet_id      = element(aws_subnet.private[*].id, count.index)
  route_table_id = aws_route_table.private-rtb.id
}


# Create route table for the public subnets
resource "aws_route_table" "public-rtb" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = format("%s-Public-Route-Table", var.name)
    },
  )
}

# Create route for the public route table and attach the Internet Gateway
resource "aws_route" "public-rtb-route" {
  route_table_id         = aws_route_table.public-rtb.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.ig.id
}

# Associate all public subnets with the public route table
resource "aws_route_table_association" "public-subnets-assoc" {
  count          = length(aws_subnet.public[*].id)
  subnet_id      = element(aws_subnet.public[*].id, count.index)
  route_table_id = aws_route_table.public-rtb.id
}

# Route private subnet internet-bound traffic through the NAT Gateway
resource "aws_route" "private-nat-route" {
  route_table_id         = aws_route_table.private-rtb.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}
```
![_new_route_tables.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_06a_new_route_tables.tf_file.png)

![success_validate_new_route_tables](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_01_networking/Automating_IAC_with_terraform-2_01_networking_06b_success_validate_new_route_tables.png)

**All route tables**
![networking_all_route_tables](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_04a_networking_all_route_tables.png)

**Private route table**
![net_private_route_table_with_subnets](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_04b_net_private_route_table_with_subnets.png)

**Public route tables**
![net_public_route_table_with_subnets](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_04c_net_public_route_table_with_subnets.png)

## AWS Identity and Access Management
### IAM and Roles
We want to pass an `IAM` role on EC2 instances to give them access to some specific resources, so we need to do the following:

**1. Create AssumeRole**
`Assume Role` uses `Security Token Service (STS)` API that returns a set of temporary security credentials that we can use to access `AWS` resources that we may not normally have access to. These temporary credentials consist of an `access key ID`, a `secret access key`, and a `security token`. Typically, we use `AssumeRole` within our account or for cross-account access.

Add the following code to a new file named `roles.tf`
```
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
```
The purpose is to allow EC2 instances to assume an IAM role and receive the permissions assigned to that role, without embedding AWS access keys in the instances.

**2. Create IAM policy for this role**
```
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
```
It allows the `role` to perform EC2 describe operations, such as retrieving information about EC2 resources. It does not grant permission to create, modify or delete EC2 resources.

**3. Attach the Policy to the IAM Role**
This is where, we will be attaching the policy which we created above, to the role we created in the first step.
```
# Attach the IAM policy to the EC2 role
resource "aws_iam_role_policy_attachment" "test-attach" {
  role       = aws_iam_role.ec2_instance_role.name
  policy_arn = aws_iam_policy.policy.arn
}
```
**4. Create an Instance Profile and interpolate the IAM Role**
```
# Create an EC2 instance profile and associate the IAM role
resource "aws_iam_instance_profile" "ip" {
  name = "aws_instance_profile_test"
  role = aws_iam_role.ec2_instance_role.name
}
```
When EC2 launch templates are configured, the instance profile allows `instances` to use the `IAM role`.

![new_roles.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_02_AWS_IAM/Automating_IAC_with_terraform-2_02_AWS_IAM_01a_new_roles.tf_file.png)

![success_validate_roles.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_02_AWS_IAM/Automating_IAC_with_terraform-2_02_AWS_IAM_01b_success_validate_roles.tf_file.png)

## Other Resources to be created
Going by our architecture, we need to do the following:

1. Create Security Groups.

2. Create Target Group for Nginx, WordPress and Tooling.
3. Create certificate from AWS certificate manager (ACM).
4. Create an External Application Load Balancer and Internal Application Load Balancer.
5. Create launch template for Bastion, Tooling, Nginx and WordPress.
6. Create an Auto Scaling Group (ASG) for Bastion, Tooling, Nginx and WordPress.
7. Create Elastic Filesystem.
8. Create Relational Database (RDS)

Let us create some Terraform configuration code to accomplish these tasks.

### 1. Create Security Groups
Security groups is created in a single file, then we are going to refrence this security group within each resources that needs it.

- Check out the terraform documentation for [security group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group)
- Check out the terraform documentation for [security group rule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group_rule)

**Create a file and name it `security.tf`, copy and paste the code below:**
```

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
```
![int_alb_bastion_webserver_data_security_group](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_01b_int_alb_bastion_webserver_data_security_group.png)

![ext_alb_success_validate](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_01a_ext_alb_success_validate.png)

![05a_other_resource_security_groups](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_05a_other_resource_security_groups.png)

**Notes:**
**1. Security group**
We used the `aws_security_group_rule` to reference another security group within a security group.

**2 Security consideration – Bastion Host SSH Access**

For this practical Terraform exercise, SSH access to the bastion host (TCP port 22) is temporarily permitted from `0.0.0.0/0` to facilitate testing and avoid interruptions caused by changes in the administrator's public IP address.

In a production deployment, SSH access would be restricted to explicitly authorised administrator IP addresses or trusted network ranges. Alternatively, AWS Systems Manager Session Manager could be implemented to provide administrative access without exposing inbound SSH to the internet.

**3. Adjustment**
HTTPS traffic was adjusted to port 443 instead of port 22.

### 2. Create Certificate From Amazon Certificate Manager (ACM)
#### Create AWS route53 hosted zone record
1. Create AWS hosted zone
```
aws route53 create-hosted-zone \
  --name samueldomain.dpdns.org \
  --caller-reference "project17-$(date +%s)" \
  --hosted-zone-config Comment="Project 17 DNS zone",PrivateZone=false \
  --profile terraform \
  --output json
```
![create_aws_route53](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_02a_create_aws_route53.png)
**Note:** AWS needs a public hosted zone in which Terraform can create the DNS validation records for the ACM certificate.

2. Check nameservers
```
aws route53 get-hosted-zone \
  --id Z053592527O3VI7SUWPT2 \
  --profile terraform \
  --query 'DelegationSet.NameServers' \
  --output table
```
![check_aws_route53_nameservers](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_02b_check_aws_route53_nameservers.png)

3. Update domain nameservers
![update_website_route53_nameservers](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_02c_update_website_route53_nameservers.png)

#### Create certificate from Amazon Certificate Manager (ACM)
Create `cert.tf` file and add the following code snippets to it.
NOTE: Read through to change the domain name to your own domain name including any other name that needs to be changed.
```

# Create a wildcard SSL/TLS certificate
resource "aws_acm_certificate" "project17" {
  domain_name       = "*.samueldomain.dpdns.org"
  validation_method = "DNS"
}

# Look up the existing public Route 53 hosted zone
data "aws_route53_zone" "project17" {
  name         = "samueldomain.dpdns.org"
  private_zone = false
}

# Create DNS records required for certificate validation
resource "aws_route53_record" "project17" {
  for_each = {
    for dvo in aws_acm_certificate.project17.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = data.aws_route53_zone.project17.zone_id
}

# Validate the certificate through DNS
resource "aws_acm_certificate_validation" "project17" {
  certificate_arn         = aws_acm_certificate.project17.arn
  validation_record_fqdns = [
    for record in aws_route53_record.project17 : record.fqdn
  ]
}
# Create DNS alias record for Tooling

resource "aws_route53_record" "tooling" {
  zone_id = data.aws_route53_zone.project17.zone_id
  name    = "tooling.samueldomain.dpdns.org"
  type    = "A"

  alias {
    name                   = aws_lb.ext-alb.dns_name
    zone_id                = aws_lb.ext-alb.zone_id
    evaluate_target_health = true
  }
}

# Create DNS alias record for WordPress

resource "aws_route53_record" "wordpress" {
  zone_id = data.aws_route53_zone.project17.zone_id
  name    = "wordpress.samueldomain.dpdns.org"
  type    = "A"

  alias {
    name                   = aws_lb.ext-alb.dns_name
    zone_id                = aws_lb.ext-alb.zone_id
    evaluate_target_health = true
  }
}
```
![new_cert.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_03a_new_cert.tf_file.png)

![03b_cert.tf_added_wordpress_tooling_alb_alias](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_03b_cert.tf_added_wordpress_tooling_alb_alias.png)

![other_resource_cert_route53.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_06a_other_resource_cert_route53.png)

![other_resource_cert_aws_cert](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_06b_other_resource_cert_aws_cert.png)

### 3. Create an external (Internet facing) Application Load Balancer (ALB)
Create a file called `alb.tf`
First `ALB` is created, secondly `target group` is created and then `listener rule` is created.

Useful Terraform Documentation, go through this documentation and understand the arguement needed for each resources:

- [ALB](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb)
- [ALB-target](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group)
- [ALB-listener](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener)

We need to create an ALB to balance the traffic between the Instances
```
# Create the external (internet-facing) Application Load Balancer

resource "aws_lb" "ext-alb" {
  name     = "ext-alb"
  internal = false

  security_groups = [
    aws_security_group.ext-alb-sg.id,
  ]

  subnets = [
    aws_subnet.public[0].id,
    aws_subnet.public[1].id
  ]

  tags = merge(
    var.tags,
    {
      Name = "ACS-ext-alb"
    },
  )

  ip_address_type    = "ipv4"
  load_balancer_type = "application"
}
```
For the **Internal Load balancer** follow the same concepts as with the external load balancer.

Add the code snippets inside the `alb.tf` file
```
# Create the internal Application Load Balancer

resource "aws_lb" "ialb" {
  name     = "ialb"
  internal = true

  security_groups = [
    aws_security_group.int-alb-sg.id,
  ]

  subnets = [
    aws_subnet.private[0].id,
    aws_subnet.private[1].id
  ]

  tags = merge(
    var.tags,
    {
      Name = "ACS-int-alb"
    },
  )

  ip_address_type    = "ipv4"
  load_balancer_type = "application"
}
```
To inform our `ALB` where to route the traffic we need to create a **Target Group** to point to its targets:
```
# Create the Nginx target group

resource "aws_lb_target_group" "nginx-tgt" {
  health_check {
    interval            = 10
    path                = "/healthstatus"
    protocol            = "HTTPS"
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2
  }

  name        = "nginx-tgt"
  port        = 443
  protocol    = "HTTPS"
  target_type = "instance"
  vpc_id      = aws_vpc.main.id
}
```
```
# Create the WordPress target group

resource "aws_lb_target_group" "wordpress-tgt" {
  health_check {
    interval            = 10
    path                = "/healthstatus"
    protocol            = "HTTPS"
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2
  }

  name        = "wordpress-tgt"
  port        = 443
  protocol    = "HTTPS"
  target_type = "instance"
  vpc_id      = aws_vpc.main.id
}
```
```
# Create the Tooling target group

resource "aws_lb_target_group" "tooling-tgt" {
  health_check {
    interval            = 10
    path                = "/healthstatus"
    protocol            = "HTTPS"
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2
  }

  name        = "tooling-tgt"
  port        = 443
  protocol    = "HTTPS"
  target_type = "instance"
  vpc_id      = aws_vpc.main.id
}
```
Then create a **Listner** for this target group:
```
# Create the external ALB HTTPS listener

resource "aws_lb_listener" "nginx-listner" {
  load_balancer_arn = aws_lb.ext-alb.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = aws_acm_certificate_validation.project17.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.nginx-tgt.arn
  }
}
```
```
# Create the internal ALB HTTPS listener

resource "aws_lb_listener" "web-listener" {
  load_balancer_arn = aws_lb.ialb.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = aws_acm_certificate_validation.project17.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wordpress-tgt.arn
  }
}

# Create the Tooling listener rule

resource "aws_lb_listener_rule" "tooling-listener" {
  listener_arn = aws_lb_listener.web-listener.arn
  priority     = 99

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tooling-tgt.arn
  }

  condition {
    host_header {
      values = ["tooling.samueldomain.dpdns.org"]
    }
  }
}
```
![04_new_alb.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_04_new_alb.tf_file.png)

![other_resource_ext-alb_target-groups](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_07a_other_resource_ext-alb_target-groups.png)

![other_resource_ext-alb_all_albs](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_07b_other_resource_ext-alb_all_albs.png)

![other_resource_ext-alb_target-groups](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_07c_other_resource_ext-alb_target-groups.png)

![other_resource_ext-alb_target-groups.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_07d_other_resource_ext-alb_target-groups.png)

Then create a new file named **output.tf**
```
output "alb_dns_name" {
  value = aws_lb.ext-alb.dns_name
}

output "alb_target_group_arn" {
  value = aws_lb_target_group.nginx-tgt.arn
}
```
![05_new_output.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_05_new_output.tf_file.png)

### 4. Storage and Database
#### (4a) Create Elastic File System
In order to create an EFS we need to create a [KMS key](https://aws.amazon.com/kms/getting-started/).
AWS Key Management Service (KMS) makes it easy to create and manage cryptographic keys and control its use across a wide range of AWS services and also in your applications.

Add the following code to **efs.tf**
```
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
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/terraform"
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
```
![08_new_etf.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_08_new_etf.tf_file.png)

![other_resource_efs_all_efs.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_09a_other_resource_efs_all_efs.png)

![09b_other_resource_efs_access_points](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_09b_other_resource_efs_access_points.png)

#### (4b) Create MySQL RDS
Let us create the `RDS` itself using this snippet of code in the `rds.tf` file:
```
# Project 17 RDS subnet group
resource "aws_db_subnet_group" "project17_db_subnet_group" {
  name = "project17-db-subnet-group"

  subnet_ids = [
    aws_subnet.private[2].id,
    aws_subnet.private[3].id
  ]

  tags = merge(var.tags, {
    Name = "Project17-RDS-Subnet-Group"
  })
}

# Project 17 MySQL RDS instance
resource "aws_db_instance" "project17_rds" {
  allocated_storage      = 50
  storage_type           = "gp3"
  engine                 = "mysql"
  engine_version         = "8.0.35"
  instance_class         = "db.t3.small"

  db_name  = "project17db"
  username = var.master_username
  password = var.master_password

  parameter_group_name   = "default.mysql8.0"
  db_subnet_group_name   = aws_db_subnet_group.project17_db_subnet_group.name
  skip_final_snapshot    = true
  vpc_security_group_ids = [aws_security_group.datalayer-sg.id]
  multi_az               = true

  tags = merge(var.tags, {
    Name = "Project17-RDS"
  })
}
```
![new_rds.tf_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_09_new_rds.tf_file.png)
**Note:** RDS reserves some memory for its operating system and management processes. Hence, t3.small has been chosen as a low-cost adaptation with a 2Gib RAM to forestall any out-of-memory issue during deployment experienced in project 15.

![10a_other_resource_rds_all_rds.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_10a_other_resource_rds_all_rds.png)

![10b_other_resource_rds_details](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_10b_other_resource_rds_details.png)

### 5. Create an Auto Scaling Group (ASG)
Now, we need to configure our ASG to be able to scale the EC2s in and out, depending on the application traffic.

Before we start configuring an ASG, we need to create the `launch template` and the the `AMI` needed. For now we are going to use a random AMI from AWS, then in project 19, we will use `Packer` to create our ami.

Based on the architecture we need for Auto Scaling groups for `bastion`, `nginx`, `wordpress` and `tooling`, we will create two files:
(a) `asg-bastion-nginx.tf` will contain Launch Template and Austoscaling group for Bastion and Nginx, while
(b) `asg-wordpress-tooling.tf` will contain Launch Template and Austoscaling group for wordpress and tooling.

Useful Terraform Documentation
Go through this documentation and understand the argument needed for each of the resources:

- [SNS-topic](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic)
- [SNS-notification](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_notification)
- [Austoscaling](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_group)
- [Launch-template](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/launch_template)

![06_bastion.sh](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_06_bastion.sh.png)

![nginx.sh](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_07_nginx.sh.png)

![10_new_wordpress.sh_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_10_new_wordpress.sh_file.png)

![11_new_tooling.sh_file](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_11_new_tooling.sh_file.png)

**Note: Technical Adaptation: Using templatefile() Instead of filebase64() for EC2 User Data**
The original Project 17 manual uses Terraform's `filebase64()` function to read and `Base64-encode` user-data scripts for EC2 launch templates. In this implementation, `templatefile()` combined with `base64encode()` is used for the `WordPress`, `Tooling` and `Nginx` launch templates.
This adaptation is necessary because these scripts require dynamic configuration values generated or supplied by Terraform, including RDS connection details, EFS filesystem and access-point identifiers, and the internal Application Load Balancer DNS name.
The `templatefile()` function renders each script by replacing its Terraform template placeholders with the appropriate infrastructure values. The resulting script is then passed through `base64encode()` to produce the Base64-encoded user data expected by the EC2 launch template.
This does not change the fundamental deployment architecture or the purpose of the original user-data scripts. It provides a more flexible way to configure application instances using values from the infrastructure being provisioned.
`filebase64()` remains suitable for scripts that do not require dynamic Terraform substitutions, such as static configuration scripts.

![12_Ubuntu Server 24.04 LTS AMI](<../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_12_Ubuntu Server 24.04 LTS AMI.png>)

![13a_updated_variables.tf](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_13a_updated_variables.tf.png)

![13b_updated_terraform.tfvars](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_13b_updated_terraform.tfvars.png)

#### Create `asg-bastion-nginx.tf` and paste the code below;
```
# Create an SNS topic for all the Auto Scaling Groups

resource "aws_sns_topic" "david-sns" {
  name = "Default_CloudWatch_Alarms_Topic"
}

# Create notifications for all the Auto Scaling Groups

resource "aws_autoscaling_notification" "david_notifications" {
  group_names = [
    aws_autoscaling_group.bastion-asg.name,
    aws_autoscaling_group.nginx-asg.name,
    aws_autoscaling_group.wordpress-asg.name,
    aws_autoscaling_group.tooling-asg.name,
  ]

  notifications = [
    "autoscaling:EC2_INSTANCE_LAUNCH",
    "autoscaling:EC2_INSTANCE_TERMINATE",
    "autoscaling:EC2_INSTANCE_LAUNCH_ERROR",
    "autoscaling:EC2_INSTANCE_TERMINATE_ERROR",
  ]

  topic_arn = aws_sns_topic.david-sns.arn
}

resource "random_shuffle" "az_list" {
  input = data.aws_availability_zones.available.names
}

# Create a launch template for the Bastion host

resource "aws_launch_template" "bastion" {
  name          = "bastion-launch-template"
  image_id      = var.ami
  instance_type = "t2.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.ip.name
  }

  vpc_security_group_ids = [
    aws_security_group.bastion_sg.id
  ]

  user_data = filebase64("${path.module}/bastion.sh")

  tag_specifications {
    resource_type = "instance"

    tags = merge(
      var.tags,
      {
        Name = "bastion-launch-template"
      }
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create a launch template for the Nginx server

resource "aws_launch_template" "nginx" {
  name          = "nginx-launch-template"
  image_id      = var.ami
  instance_type = "t2.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.ip.name
  }

  vpc_security_group_ids = [
    aws_security_group.nginx-sg.id
  ]

  user_data = base64encode(templatefile("${path.module}/nginx.sh", {
    internal_alb_dns = aws_lb.ialb.dns_name
  }))

  tag_specifications {
    resource_type = "instance"

    tags = merge(
      var.tags,
      {
        Name = "nginx-launch-template"
      }
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create an Auto Scaling Group for Bastion hosts

resource "aws_autoscaling_group" "bastion-asg" {
  name                      = "bastion-asg"
  max_size                  = 2
  min_size                  = 1
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 1

  vpc_zone_identifier = [
    aws_subnet.public[0].id,
    aws_subnet.public[1].id,
  ]

  launch_template {
    id      = aws_launch_template.bastion.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "bastion-launch-template"
    propagate_at_launch = true
  }
}

# Create an Auto Scaling Group for Nginx servers

resource "aws_autoscaling_group" "nginx-asg" {
  name                      = "nginx-asg"
  max_size                  = 2
  min_size                  = 1
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 1

  vpc_zone_identifier = [
    aws_subnet.public[0].id,
    aws_subnet.public[1].id,
  ]

  launch_template {
    id      = aws_launch_template.nginx.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "nginx-launch-template"
    propagate_at_launch = true
  }
}

# Attach the Nginx Auto Scaling Group to its target group

resource "aws_autoscaling_attachment" "asg_attachment_nginx" {
  autoscaling_group_name = aws_autoscaling_group.nginx-asg.id
  alb_target_group_arn   = aws_lb_target_group.nginx-tgt.arn
}
```
![14_new_asg-bastion-nginx.tf](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_14_new_asg-bastion-nginx.tf.png)

#### Create `asg-wordpress-tooling.tf` and paste the code:
```
# Create a launch template for WordPress

resource "aws_launch_template" "wordpress-launch-template" {
  name          = "wordpress-launch-template"
  image_id      = var.ami
  instance_type = "t2.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.ip.name
  }

  vpc_security_group_ids = [
    aws_security_group.webserver-sg.id
  ]

  user_data = base64encode(templatefile("${path.module}/wordpress.sh", {
  db_host_b64      = base64encode(aws_db_instance.project17_rds.address)
  db_name_b64      = base64encode(aws_db_instance.project17_rds.db_name)
  db_user_b64      = base64encode(var.master_username)
  db_password_b64  = base64encode(var.master_password)
  efs_id           = aws_efs_file_system.project17_efs.id
  efs_access_point = aws_efs_access_point.project17_wordpress.id
  aws_region       = var.region
  }))

  tag_specifications {
    resource_type = "instance"

    tags = merge(
      var.tags,
      {
        Name = "wordpress-launch-template"
      }
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create an Auto Scaling Group for WordPress

resource "aws_autoscaling_group" "wordpress-asg" {
  name                      = "wordpress-asg"
  max_size                  = 2
  min_size                  = 1
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 1

  vpc_zone_identifier = [
    aws_subnet.private[0].id,
    aws_subnet.private[1].id,
  ]

  launch_template {
    id      = aws_launch_template.wordpress-launch-template.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "wordpress-launch-template"
    propagate_at_launch = true
  }
    depends_on = [
    aws_efs_mount_target.project17_subnet_1,
    aws_efs_mount_target.project17_subnet_2
  ]
}

# Attach the WordPress Auto Scaling Group to its target group

resource "aws_autoscaling_attachment" "asg_attachment_wordpress" {
  autoscaling_group_name = aws_autoscaling_group.wordpress-asg.id
  alb_target_group_arn   = aws_lb_target_group.wordpress-tgt.arn
}

# Create a launch template for Tooling

resource "aws_launch_template" "tooling-launch-template" {
  name          = "tooling-launch-template"
  image_id      = var.ami
  instance_type = "t2.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.ip.name
  }

  vpc_security_group_ids = [
    aws_security_group.webserver-sg.id
  ]

  user_data = base64encode(templatefile("${path.module}/tooling.sh", {
  db_host_b64      = base64encode(aws_db_instance.project17_rds.address)
  db_name_b64      = base64encode(aws_db_instance.project17_rds.db_name)
  db_user_b64      = base64encode(var.master_username)
  db_password_b64  = base64encode(var.master_password)
  efs_id           = aws_efs_file_system.project17_efs.id
  efs_access_point = aws_efs_access_point.project17_tooling.id
  }))

  tag_specifications {
    resource_type = "instance"

    tags = merge(
      var.tags,
      {
        Name = "tooling-launch-template"
      }
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create an Auto Scaling Group for Tooling

resource "aws_autoscaling_group" "tooling-asg" {
  name                      = "tooling-asg"
  max_size                  = 2
  min_size                  = 1
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 1

  vpc_zone_identifier = [
    aws_subnet.private[0].id,
    aws_subnet.private[1].id,
  ]

  launch_template {
    id      = aws_launch_template.tooling-launch-template.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "tooling-launch-template"
    propagate_at_launch = true
  }
    depends_on = [
    aws_efs_mount_target.project17_subnet_1,
    aws_efs_mount_target.project17_subnet_2
  ]
}

# Attach the Tooling Auto Scaling Group to its target group

resource "aws_autoscaling_attachment" "asg_attachment_tooling" {
  autoscaling_group_name = aws_autoscaling_group.tooling-asg.id
  alb_target_group_arn   = aws_lb_target_group.tooling-tgt.arn
}
```
![15_new_asg-wordpress-tooling.tf](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_15_new_asg-wordpress-tooling.tf.png)
**Note:**
Both wordpress and tooling launch templates use templatefile() to supply the variables expected by `tooling.sh` and `wordpress.sh`.

![16_final_reviewed_wordpress.sh](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_16_final_reviewed_wordpress.sh.png)
**Note:**
The previous `wordpress.sh` ran its `efs` mount once `(mount -a`). To make it more reliable, it attempts the mount up to 12 times, waits 10 seconds between failed attempts, verifies that the directory is genuinely mounted, and if all attempts fail, `set -Eeuo pipefail` causes the script to stop rather than silently continue with WordPress files being written to the local instance disk.

![18_final_reviewed_rds.tf](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_18_final_reviewed_rds.tf.png)
**Note:**
A final check to confirm `MySQL 8.0.35` is available for new instances in the `eu-north-1` region failed. Hence, the database engine was changed to the next available engine - `MuSQL 8.0.46`.

![17_terraform_plan](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_17_terraform_plan.png)

![19_success_terraform_apply](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_19_success_terraform_apply.png)
**Note:**
1. During `terraform apply`, the deployment encountered an EC2 instance-launch failure for all ASGs with the message “The requested configuration is currently not supported”. Hence, a check confirmed that the `t2.small` instance type was not supported in the `eu-north-1` region and was changed in all the launch templates (Bastion, Nginx, WordPress and Tooling) to the supported `t3.small` instance type. The remaining deployment completed successfully.
2. Terraform was used to reconcile the existing resources created with the corrected t3.small launch templates using the commands:
```
terraform plan -no-color > project17-recovery-plan.txt
```
and then
```
grep -n -E '^  # aws_launch_template\.|^  # aws_autoscaling_group\.|^Plan:' project17-recovery-plan.txt
```
The results showed that:
- All four Auto Scaling Groups are tainted, so Terraform plans to replace them.
- All four launch templates will be updated in place to use the corrected `t3.small` instance type.
- Overall, Terraform proposes 8 additions, 4 changes and 4 destructions.

![08a_other_resource_asg_launch_templates.p](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_08a_other_resource_asg_launch_templates.png)

![08b_other_resource_asg_all_ASGs](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_08b_other_resource_asg_all_ASGs.png)

![08c_other_resource_asg_all_instances.](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_08c_other_resource_asg_all_instances.png)

![11a_other_resource_terraform_destroy](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_11a_other_resource_terraform_destroy.png)

![11b_other_resource_terraform_destroy](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_11b_other_resource_terraform_destroy.png)

![11c_other_resource_terraform_destroy](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_aws_screenshots/Automating_IAC_with_terraform-2_aws_screenshots_11c_other_resource_terraform_destroy.png)

## Troubleshooting
**Nginx target group unhealthy**
A quick check at the health status of wordpress, nginx and tooling target groups showed that the `nginx target group` was unhealthy.

It was found that the Nginx startup script contained accidental terminal commands at its beginning (before the shebang line), preventing the user-data script from executing correctly as can be seen here:

![nginx.sh](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_03_other_resources/Automating_IAC_with_terraform-2_03_other_resources_07_nginx.sh.png)

 The two lines were removed leaving a valid Bash script.

 ![01a_change_invalid_script](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_04_troubleshooting/Automating_IAC_with_terraform-2_04_troubleshooting_01a_change_invalid_script.png)

 After updating the launch template and replacing the old Nginx instance, the new instance started successfully and passed the HTTPS /healthstatus health check and was confirmed healthy.

![01b_nginx_healthy](../Automating_IAC_with_terraform-2_02_images/Automating_IAC_with_terraform-2_04_troubleshooting/Automating_IAC_with_terraform-2_04_troubleshooting_01b_nginx_healthy.png)

## Conclusion
This project has fully automated the creation of AWS Infrastructure for 2 websites with `Terraform`.



# Section 2 - Remediation Implementation Project 17

## Overview
This section addresses issues raised based on project 17 assessment and feedback.
Detailed snapshots of remediation implementations can be found [here](../Remediation-terraform-2/Remediation-terraform-2_02_images)

## 1. Terraform Source Code and Repository Structure
All original Terraform configuration files, Bash scripts, variable definitions, provider configurations and outputs for this project is available on this GitHub repository. [Find here...](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/17_AUTOMATING_IAC_WITH_TERRAFORM-2/Terraform_Source)

 Sensitive files, including Terraform state files, private keys, credentials and confidential variable files are excluded.
 Provide a sanitised `terraform.tfvars.example` file and an appropriate `.gitignore`.

**Github repository**
![ithub_terraform_source](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_19a_github_terraform_source.png)

**gitignore file**
![create_gitignore_file](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_06a_create_gitignore_file.png)

**sanitised terraform.tfvars.example file**
![example.tf_master_password_removed](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09d_example.tf_master_password_removed.png)

## 2. Security and Access Management
SSH access was permitted to the bastion host from a trusted administrative IP (/32) address demonstrating a more secure implementation.

![update_bastion.tf_security_rule](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_04a_update_bastion.tf_security_rule.png)

## 3. Database Credential Management
The remediation introduced credential management using AWS Secrets Manager was adopted with restricted IAM permissions for retrieving the required credentials.

Since sensitive information can be exposed through Terraform state, some actions taken to secure sensitive information included:
- Exclude .tfstate files from `GitHub` using `gitignore` (see above)
- Exclude .tfvars files containing real values
- Exclude Terraform plan files and private keys
- Publish a sanitised `terraform.tfvars.example`
- Keep actual credentials out of the published source repository.

Moreover, a separate `IAM` application instance profile was created for applications that need to access `RDS` credentials and separated from IAM infrastructure permissions required by `nginx` and `bastion`. Only the application role receives permission to retrieve the `RDS` secret from Secrets Manager.
This prevents infrastructure instances from receiving unnecessary access to database credentials.

**IAM role for wordpress and tooling**

![create_dedicated_IAM_role_for_wordpress_tooling_instances](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_08a_create_dedicated_IAM_role_for_wordpress_tooling_instances.png)

![success_separated_IAM_role_for_wordpress_tooling_instances](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_08b_success_separated_IAM_role_for_wordpress_tooling_instances.png)

**RDS managed password implementation**

![rds_managed_master_password](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09a_rds_managed_master_password.png)

![09b_variable.tf_master_password](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09b_variable.tf_master_password.png)

**IAM policy and retrieval**

![09f_roles.tf_IAM_secret_manager_policy](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09f_roles.tf_IAM_secret_manager_policy.png)

![09g_roles.tf_limit_retrieval_to_specific_IAM_secret](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09g_roles.tf_limit_retrieval_to_specific_IAM_secret.png)

**Wordpress and tooling use `Secrets Manager`**

![10b_wordpress_gets_credentials_from_secrets_manager](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10b_wordpress_gets_credentials_from_secrets_manager.png)

![10c_tooling_gets_credentials_from_secrets_manager](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10c_tooling_gets_credentials_from_secrets_manager.png)

![10d_tooling.sh_gets_redentials_from_secrets_manager](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10d_tooling.sh_gets_redentials_from_secrets_manager.png)

**Secure database credential retrieval using AWS Secrets Manager**

The original implementation passed the RDS master username and password to application instances through Terraform user-data, using Base64 encoding. Base64 is an encoding mechanism, not encryption, and therefore does not provide adequate protection for database credentials.

This revised implementation uses Amazon RDS managed master credentials in AWS Secrets Manager. WordPress and Tooling EC2 instances receive the RDS secret ARN and retrieve the credentials at startup using their dedicated application IAM role.
A narrowly scoped IAM policy grants that role permission to call `secretsmanager:GetSecretValue` on the specific Project 17 RDS secret. This removes the need to pass the database password through Terraform user-data.

Terraform state must still be protected because it can contain sensitive infrastructure information, including secret-related values.


## 4. Documentation Accuracy and Consistency

**Final variables.tf configurations**

![final_variable.tf_configuration](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09h_final_variable.tf_configuration.png)

**Final `rds.tf` configurations**

![final_rds.tf_configuration](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10e_final_rds.tf_configuration.png)

**Final input configurations**

![final_configuration_terraform_tfvars_example_file](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_05b_final_configuration_terraform_tfvars_example_file.png)

####  Authoritative Terraform configuration

The `Terraform source files` published in the Project 17 Terraform_Source directory constitute the authoritative final configuration for all Project 17 infrastructure implementation activities. They reflect the final configuration adopted following troubleshooting and validation. Earlier unsuccessful configuration values are retained only as evidence of the issues encountered and the corrective actions taken.

## 5. End-to-End Infrastructure Validation

The evidence below demonstrate both the WordPress and Tooling applications were accessible through their respective HTTPS domains.

The end-to-end deployment validation demonstrated successful database connectivity through the Tooling application registration process, shared-storage integration through the mounting of the same EFS file system by the WordPress and Tooling instances, and application request routing through the respective load balancers. Both websites were successfully accessed through their HTTPS domains, demonstrating that the deployed infrastructure and applications functioned as intended.

### Wordpress website validation

![wordpress_website_installation](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15a_wordpress_website_installation.png)

![wordpress_install_site_details](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15b_wordpress_install_site_details.png)

![success_wordpress_install](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15c_success_wordpress_install.png)

![success_wordpress_login](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15d_success_wordpress_login.png)

![success_wordpress_login_secure](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15e_success_wordpress_login_secure.png)

![success_wordpress_sample_page](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15f_success_wordpress_sample_page.png)

### Tooling website validation

![tooling_website_online](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16b_tooling_website_online.png)

![tooling_website_registration](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16d_tooling_website_registration.png)

![tooling_website_online_https](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16c_tooling_website_online_https.png)

![tooling_target_group_healthy](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16a_tooling_target_group_healthy.png)

![tooling_website_login_page](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16f_tooling_website_login_page.png)

![tooling_website_access](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16e_tooling_website_access.png)

### Shared storage integration (EFS mount)

![wordpress_gets_credentials_from_secrets_manager](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10b_wordpress_gets_credentials_from_secrets_manager.png)

![tooling_gets_credentials_from_secrets_manager](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10c_tooling_gets_credentials_from_secrets_manager.png)

![tooling.sh_gets_redentials_from_secrets_manager](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10d_tooling.sh_gets_redentials_from_secrets_manager.png)

## 6. Terraform Best Practices

1. Evidence of the following commands and their outcomes is shown below:
```
    - terraform fmt -check
    - terraform init
    - terraform validate
    - terraform plan
    - terraform apply
```
![success_terraform_init_and_validation](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_12a_success_terraform_init_and_validation.png)

![success_terraform_plan](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_12b_success_terraform_plan.png)

![success_terraform_apply](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_12c_success_terraform_apply.png)

2. The snapshot below demonstrate that running terraform plan after a successful deployment produced no unintended infrastructure changes.

![terraform_post_deployment_drift_no_changes](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_17a_terraform_post_deployment_drift_no_changes.png)

3. The following Terraform cleanup is evidenced below:

![terraform_destroy_plan](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_18a_terraform_destroy_plan.png)

![terraform_destroy_apply_completed](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_18b_terraform_destroy_apply_completed.png)

![confirm_terraform_destroy](../Remediation-terraform-2/Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_18c_confirm_terraform_destroy.png)

## 7. Professional Development and LinkedIn

My learning experience on LinkedIn, highlighting the architecture implemented, the challenges encountered, troubleshooting approach and the lessons learnt are well documented. See original implementation Linkedin post [here](https://lnkd.in/p/eWHNmC8Z) and remediation Linkedin post [here](https://lnkd.in/p/eA7mqmbE).

## 8. Conclusion

This remediation implementations strengthen Terraform knowledge, technical due diligence, security consciousness, infrastructure reproducibility and readiness for professional DevOps and Cloud Engineering responsibilities.