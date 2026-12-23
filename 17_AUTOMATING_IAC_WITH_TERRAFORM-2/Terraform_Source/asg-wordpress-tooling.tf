# Create a launch template for WordPress

resource "aws_launch_template" "wordpress-launch-template" {
  name          = "wordpress-launch-template"
  image_id      = var.ami
  instance_type = "t3.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.application_ip.name
  }

  vpc_security_group_ids = [
    aws_security_group.webserver-sg.id
  ]

  user_data = base64encode(templatefile("${path.module}/wordpress.sh", {
    db_host          = aws_db_instance.project17_rds.address
    db_name          = aws_db_instance.project17_rds.db_name
    db_secret_arn    = aws_db_instance.project17_rds.master_user_secret[0].secret_arn
    efs_id           = aws_efs_file_system.project17_efs.id
    efs_access_point = aws_efs_access_point.project17_wordpress.id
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
  lb_target_group_arn    = aws_lb_target_group.wordpress-tgt.arn
}

# Create a launch template for Tooling

resource "aws_launch_template" "tooling-launch-template" {
  name          = "tooling-launch-template"
  image_id      = var.ami
  instance_type = "t3.small"
  key_name      = var.keypair

  iam_instance_profile {
    name = aws_iam_instance_profile.application_ip.name
  }

  vpc_security_group_ids = [
    aws_security_group.webserver-sg.id
  ]

  user_data = base64gzip(templatefile("${path.module}/tooling.sh", {
    db_host          = aws_db_instance.project17_rds.address
    db_name          = aws_db_instance.project17_rds.db_name
    db_secret_arn    = aws_db_instance.project17_rds.master_user_secret[0].secret_arn
    efs_id           = aws_efs_file_system.project17_efs.id
    efs_access_point = aws_efs_access_point.project17_tooling.id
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
  lb_target_group_arn    = aws_lb_target_group.tooling-tgt.arn
}
