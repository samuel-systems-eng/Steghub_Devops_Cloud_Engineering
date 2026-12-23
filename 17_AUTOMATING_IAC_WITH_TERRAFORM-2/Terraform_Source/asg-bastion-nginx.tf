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
  instance_type = "t3.small"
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
  instance_type = "t3.small"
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
  lb_target_group_arn    = aws_lb_target_group.nginx-tgt.arn
}
