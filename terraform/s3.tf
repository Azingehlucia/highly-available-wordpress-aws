resource "random_id" "backup_bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "wordpress_backups" {
  bucket = "${var.project_name}-backups-${random_id.backup_bucket_suffix.hex}"

  tags = {
    Name        = "${var.project_name}-backups"
    Environment = "production"
    Purpose     = "WordPress backups"
  }
}

resource "aws_s3_bucket_public_access_block" "wordpress_backups" {
  bucket = aws_s3_bucket.wordpress_backups.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "wordpress_backups" {
  bucket = aws_s3_bucket.wordpress_backups.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "wordpress_backups" {
  bucket = aws_s3_bucket.wordpress_backups.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "wordpress_backups" {
  bucket = aws_s3_bucket.wordpress_backups.id

  rule {
    id     = "retain-backups"
    status = "Enabled"

    filter {}

    expiration {
      days = 30
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

output "wordpress_backup_bucket_name" {
  description = "S3 bucket for WordPress backups"
  value       = aws_s3_bucket.wordpress_backups.bucket
}
