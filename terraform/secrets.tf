resource "aws_ssm_parameter" "wordpress_db_password" {
  name        = "/${var.project_name}/database/password"
  description = "WordPress database password"
  type        = "SecureString"
  value       = var.db_password

  tags = {
    Project   = "HighlyAvailableWordPress"
    ManagedBy = "Terraform"
  }
}

# Generate shared WordPress authentication keys
resource "random_password" "wordpress_auth_salts" {
  for_each = toset([
    "AUTH_KEY",
    "SECURE_AUTH_KEY",
    "LOGGED_IN_KEY",
    "NONCE_KEY",
    "AUTH_SALT",
    "SECURE_AUTH_SALT",
    "LOGGED_IN_SALT",
    "NONCE_SALT"
  ])

  length  = 64
  special = true
}

# Store shared authentication keys securely in SSM
resource "aws_ssm_parameter" "wordpress_auth_salts" {
  name        = "/${var.project_name}/wordpress/auth-salts"
  description = "Shared WordPress authentication keys and salts"
  type        = "SecureString"

  value = jsonencode({
    for key, salt in random_password.wordpress_auth_salts :
    key => salt.result
  })

  tags = {
    Project   = "HighlyAvailableWordPress"
    ManagedBy = "Terraform"
  }
}
