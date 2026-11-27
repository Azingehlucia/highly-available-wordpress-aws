packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.3.0"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ami_name" {
  type    = string
  default = "highly-available-wordpress"
}


source "amazon-ebs" "wordpress" {
  region        = var.aws_region
  instance_type = var.instance_type

  ami_name = "${var.ami_name}-{{timestamp}}"

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }

    owners      = ["099720109477"]
    most_recent = true
  }

  ssh_username = "ubuntu"

  tags = {
    Name      = var.ami_name
    Project   = "HighlyAvailableWordPress"
    ManagedBy = "Packer"
  }
}


build {
  name = "wordpress-ami"

  sources = [
    "source.amazon-ebs.wordpress"
  ]

  provisioner "shell" {
    script = "scripts/install-wordpress.sh"
  }
}
