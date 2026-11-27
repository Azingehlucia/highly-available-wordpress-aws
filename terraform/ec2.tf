
# --------------------------------------------------
# EC2 LAUNCH TEMPLATE
# --------------------------------------------------

resource "aws_launch_template" "wordpress" {
  name_prefix   = "${var.project_name}-wordpress-"
  image_id      = var.wordpress_ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [
    aws_security_group.wordpress.id
  ]

  # Require IMDSv2 for improved instance metadata security
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.project_name}-wordpress"
      Tier = "Private-Application"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# --------------------------------------------------
# WORDPRESS AUTO SCALING GROUP
# --------------------------------------------------

resource "aws_autoscaling_group" "wordpress" {
  name = "${var.project_name}-wordpress-asg"

  min_size         = var.asg_min_size
  desired_capacity = var.asg_desired_capacity
  max_size         = var.asg_max_size

  vpc_zone_identifier = [
    for subnet in aws_subnet.private_app : subnet.id
  ]

  target_group_arns = [
    aws_lb_target_group.wordpress.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.wordpress.id
    version = aws_launch_template.wordpress.latest_version
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-wordpress-asg"
    propagate_at_launch = true
  }

  tag {
    key                 = "Project"
    value               = "HighlyAvailableWordPress"
    propagate_at_launch = true
  }
}
