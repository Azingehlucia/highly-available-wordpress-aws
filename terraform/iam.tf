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
