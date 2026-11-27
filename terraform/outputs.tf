
output "vpc_id" {
  description = "ID of the WordPress VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the WordPress VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = { for key, subnet in aws_subnet.public : key => subnet.id }
}

output "private_app_subnet_ids" {
  description = "IDs of the private application subnets"
  value       = { for key, subnet in aws_subnet.private_app : key => subnet.id }
}

output "private_db_subnet_ids" {
  description = "IDs of the private database subnets"
  value       = { for key, subnet in aws_subnet.private_db : key => subnet.id }
}

output "availability_zones" {
  description = "Availability zones used by the project"
  value       = local.availability_zones
}

