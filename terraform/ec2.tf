
# --------------------------------------------------
# EC2 LAUNCH TEMPLATE
# --------------------------------------------------

resource "aws_launch_template" "wordpress" {
  depends_on = [
    aws_iam_role_policy.wordpress_ssm,
    aws_iam_role_policy.wordpress_s3_backups,
    aws_iam_role_policy.wordpress_cloudwatch
  ]
  name_prefix   = "${var.project_name}-wordpress-"
  image_id      = var.wordpress_ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [
    aws_security_group.wordpress.id
  ]
  iam_instance_profile {
    name = aws_iam_instance_profile.wordpress.name
  }

  user_data = base64encode(templatefile("${path.module}/../scripts/wordpress-user-data.sh.tftpl", {
    aws_region            = var.aws_region
    project_name          = var.project_name
    db_host               = aws_db_instance.wordpress.address
    db_name               = var.db_name
    db_username           = var.db_username
    db_password_parameter = aws_ssm_parameter.wordpress_db_password.name
    efs_file_system_id    = aws_efs_file_system.wordpress.id
    efs_access_point_id   = aws_efs_access_point.wordpress.id
    backup_bucket         = aws_s3_bucket.wordpress_backups.bucket
    backup_script_b64     = filebase64("${path.module}/../scripts/backup.sh")
    cloudwatch_config_b64 = filebase64("${path.module}/../cloudwatch/amazon-cloudwatch-agent.json")
  }))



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
