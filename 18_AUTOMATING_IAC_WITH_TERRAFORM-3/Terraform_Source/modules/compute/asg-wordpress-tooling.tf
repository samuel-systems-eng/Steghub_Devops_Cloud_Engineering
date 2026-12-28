# Create a launch template for WordPress

resource "aws_launch_template" "wordpress-launch-template" {
  name          = "wordpress-launch-template"
  image_id      = var.ami_id
  instance_type = "t3.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.application_ip.name
  }

  vpc_security_group_ids = [
    var.webserver_sg_id
  ]

  user_data = base64encode(templatefile("${path.module}/wordpress.sh", {
    db_host          = var.db_address
    db_name          = var.db_name
    db_secret_arn    = var.master_user_secret_arn
    efs_id           = var.efs_file_system_id
    efs_access_point = var.wordpress_access_point_id
    aws_region       = var.region
  }))
  depends_on = [
    aws_iam_role_policy_attachment.application_secrets_policy_attachment
  ]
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
    var.private_subnet_ids[0],
    var.private_subnet_ids[1],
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
}

# Attach the WordPress Auto Scaling Group to its target group

resource "aws_autoscaling_attachment" "asg_attachment_wordpress" {
  autoscaling_group_name = aws_autoscaling_group.wordpress-asg.id
  lb_target_group_arn    = var.wordpress_target_group_arn
}

# Create a launch template for Tooling

resource "aws_launch_template" "tooling-launch-template" {
  name          = "tooling-launch-template"
  image_id      = var.ami_id
  instance_type = "t3.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.application_ip.name
  }

  vpc_security_group_ids = [
    var.webserver_sg_id
  ]

  user_data = base64gzip(templatefile("${path.module}/tooling.sh", {
    db_host          = var.db_address
    db_name          = var.db_name
    db_secret_arn    = var.master_user_secret_arn
    efs_id           = var.efs_file_system_id
    efs_access_point = var.tooling_access_point_id
    aws_region       = var.region
  }))

  depends_on = [
    aws_iam_role_policy_attachment.application_secrets_policy_attachment
  ]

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
    var.private_subnet_ids[0],
    var.private_subnet_ids[1],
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
}

# Attach the Tooling Auto Scaling Group to its target group

resource "aws_autoscaling_attachment" "asg_attachment_tooling" {
  autoscaling_group_name = aws_autoscaling_group.tooling-asg.id
  lb_target_group_arn    = var.tooling_target_group_arn
}
