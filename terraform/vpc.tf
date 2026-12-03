
# --------------------------------------------------
# AVAILABILITY ZONES
# --------------------------------------------------

locals {
  availability_zones = [
    "us-east-1a",
    "us-east-1b"
  ]

  public_subnets = {
    public_a = {
      cidr = "10.20.1.0/24"
      az   = "us-east-1a"
    }
    public_b = {
      cidr = "10.20.2.0/24"
      az   = "us-east-1b"
    }
  }

  private_app_subnets = {
    app_a = {
      cidr = "10.20.11.0/24"
      az   = "us-east-1a"
    }
    app_b = {
      cidr = "10.20.12.0/24"
      az   = "us-east-1b"
    }
  }

  private_db_subnets = {
    db_a = {
      cidr = "10.20.21.0/24"
      az   = "us-east-1a"
    }
    db_b = {
      cidr = "10.20.22.0/24"
      az   = "us-east-1b"
    }
  }
}


# --------------------------------------------------
# VPC
# --------------------------------------------------

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# --------------------------------------------------
# INTERNET GATEWAY
# --------------------------------------------------

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# --------------------------------------------------
# PUBLIC SUBNETS
# --------------------------------------------------

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${each.key}"
    Tier = "Public"
  }
}

# --------------------------------------------------
# PRIVATE APPLICATION SUBNETS
# --------------------------------------------------

resource "aws_subnet" "private_app" {
  for_each = local.private_app_subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = {
    Name = "${var.project_name}-${each.key}"
    Tier = "Private-Application"
  }
}

# --------------------------------------------------
# PRIVATE DATABASE SUBNETS
# --------------------------------------------------

resource "aws_subnet" "private_db" {
  for_each = local.private_db_subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = {
    Name = "${var.project_name}-${each.key}"
    Tier = "Private-Database"
  }
}

# --------------------------------------------------
# PUBLIC ROUTE TABLE
# --------------------------------------------------

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# --------------------------------------------------
# PUBLIC ROUTE TABLE ASSOCIATIONS
# --------------------------------------------------

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# --------------------------------------------------
# PRIVATE APPLICATION ROUTE TABLES
# --------------------------------------------------

resource "aws_route_table" "private_app" {
  for_each = aws_subnet.private_app

  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${each.key}-private-app-rt"
    Tier = "Private-Application"
  }
}

resource "aws_route_table_association" "private_app" {
  for_each = aws_subnet.private_app

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_app[each.key].id
}

# --------------------------------------------------
# PRIVATE DATABASE ROUTE TABLES
# --------------------------------------------------

resource "aws_route_table" "private_db" {
  for_each = aws_subnet.private_db

  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${each.key}-private-db-rt"
    Tier = "Private-Database"
  }
}

resource "aws_route_table_association" "private_db" {
  for_each = aws_subnet.private_db

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_db[each.key].id
}
