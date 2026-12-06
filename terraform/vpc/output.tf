output "region" {
  value = var.region
}

output "vpc_name" {
  value = var.vpc_name
}

output "vpc_cidr" {
  value = var.vpc_cidr
}

output "public_subnet_cidr_block_1" {
  value = var.public_subnet_cidr_block_1
}

output "public_subnet_cidr_block_2" {
  value = var.public_subnet_cidr_block_2
}

output "public_subnet_cidr_block_3" {
  value = var.public_subnet_cidr_block_3
}

output "private_subnet_cidr_block_1" {
  value = var.private_subnet_cidr_block_1
} 

output "private_subnet_cidr_block_2" {
  value = var.private_subnet_cidr_block_2
}

output "private_subnet_cidr_block_3" {
  value = var.private_subnet_cidr_block_3
}

output "minishop-internet-gateway" {
  value = aws_internet_gateway.minishop-igw.id
}

output "minishop-nat-gateway" {
  value = aws_nat_gateway.minishop-nat-gateway.id
}
output "minishop-elastic-ip" {
  value = aws_eip.minishop-nat-eip.id
}