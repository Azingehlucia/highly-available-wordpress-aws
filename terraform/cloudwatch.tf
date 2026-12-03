# --------------------------------------------------
# CLOUDWATCH LOG GROUPS
# --------------------------------------------------

resource "aws_cloudwatch_log_group" "wordpress_apache_access" {
  name              = "/highly-available-wordpress/apache/access"
  retention_in_days = 30
}

resource "aws_cloudwatch_log_group" "wordpress_apache_error" {
  name              = "/highly-available-wordpress/apache/error"
  retention_in_days = 30
}

resource "aws_cloudwatch_log_group" "wordpress_backup" {
  name              = "/highly-available-wordpress/backup"
  retention_in_days = 30
}

# --------------------------------------------------
# EC2 AUTO SCALING CPU ALARM
# --------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "wordpress_cpu" {
  alarm_name          = "${var.project_name}-high-cpu"
  alarm_description   = "WordPress Auto Scaling group CPU utilisation is high."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.wordpress.name
  }
}

# --------------------------------------------------
# RDS CPU ALARM
# --------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "wordpress_rds_cpu" {
  alarm_name          = "${var.project_name}-rds-high-cpu"
  alarm_description   = "WordPress RDS database CPU utilisation is high."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.wordpress.id
  }
}

# --------------------------------------------------
# APPLICATION LOAD BALANCER 5XX ALARM
# --------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "wordpress_alb_5xx" {
  alarm_name          = "${var.project_name}-alb-5xx-errors"
  alarm_description   = "WordPress ALB is returning an elevated number of target 5XX errors."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = aws_lb.wordpress.arn_suffix
    TargetGroup  = aws_lb_target_group.wordpress.arn_suffix
  }
}
