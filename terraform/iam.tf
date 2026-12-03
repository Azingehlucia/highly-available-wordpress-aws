# IAM ROLE FOR WORDPRESS EC2 INSTANCES
resource "aws_iam_role" "wordpress" {
  name = "${var.project_name}-wordpress-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

# ALLOW WORDPRESS TO READ ITS ENCRYPTED PARAMETERS
resource "aws_iam_role_policy" "wordpress_ssm" {
  name = "${var.project_name}-ssm-policy"
  role = aws_iam_role.wordpress.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"
        Action = ["ssm:GetParameter"]

        Resource = [
          aws_ssm_parameter.wordpress_db_password.arn,
          aws_ssm_parameter.wordpress_auth_salts.arn
        ]
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = "*"

        Condition = {
          StringEquals = {
            "kms:ViaService" = "ssm.${var.aws_region}.amazonaws.com"

            "kms:EncryptionContext:PARAMETER_ARN" = [
              aws_ssm_parameter.wordpress_db_password.arn,
              aws_ssm_parameter.wordpress_auth_salts.arn
            ]
          }
        }
      }
    ]
  })
}

# INSTANCE PROFILE ATTACHED TO EC2
resource "aws_iam_instance_profile" "wordpress" {
  name = "${var.project_name}-wordpress-profile"
  role = aws_iam_role.wordpress.name
}

# ALLOW WORDPRESS INSTANCES TO MANAGE BACKUP OBJECTS IN S3
resource "aws_iam_role_policy" "wordpress_s3_backups" {
  name = "${var.project_name}-s3-backup-policy"
  role = aws_iam_role.wordpress.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = aws_s3_bucket.wordpress_backups.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ]
        Resource = "${aws_s3_bucket.wordpress_backups.arn}/*"
      }
    ]
  })
}
# ALLOW WORDPRESS INSTANCES TO PUBLISH CLOUDWATCH METRICS AND LOGS
resource "aws_iam_role_policy" "wordpress_cloudwatch" {
  name = "${var.project_name}-cloudwatch-policy"
  role = aws_iam_role.wordpress.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "HighlyAvailableWordPress"
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:*:log-group:/highly-available-wordpress/*:*"
      }
    ]
  })
}
