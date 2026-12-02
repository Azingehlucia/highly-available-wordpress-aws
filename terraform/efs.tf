
# --------------------------------------------------
# EFS SECURITY GROUP
# --------------------------------------------------

resource "aws_security_group" "efs" {
  name        = "${var.project_name}-efs-sg"
  description = "Allow NFS access from WordPress servers"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "NFS from WordPress application servers"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.wordpress.id]
  }

  tags = {
    Name = "${var.project_name}-efs-sg"
  }
}

# --------------------------------------------------
# ENCRYPTED EFS FILE SYSTEM
# --------------------------------------------------

resource "aws_efs_file_system" "wordpress" {
  creation_token = "${var.project_name}-efs"
  encrypted      = true

  tags = {
    Name = "${var.project_name}-efs"
  }
}

# --------------------------------------------------
# EFS MOUNT TARGETS
# ONE IN EACH AVAILABILITY ZONE
# --------------------------------------------------

resource "aws_efs_mount_target" "wordpress" {
  for_each = aws_subnet.private_app

  file_system_id  = aws_efs_file_system.wordpress.id
  subnet_id       = each.value.id
  security_groups = [aws_security_group.efs.id]
}


# --------------------------------------------------
# EFS ACCESS POINT FOR WORDPRESS UPLOADS
# --------------------------------------------------

resource "aws_efs_access_point" "wordpress" {
  file_system_id = aws_efs_file_system.wordpress.id

  posix_user {
    uid = 33
    gid = 33
  }

  root_directory {
    path = "/wordpress/uploads"

    creation_info {
      owner_uid   = 33
      owner_gid   = 33
      permissions = "0755"
    }
  }

  tags = {
    Name = "${var.project_name}-uploads"
  }
}
