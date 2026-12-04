
# VPC ID
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.my_vpc.id
}

# Public Subnet ID (EC2)
output "public_subnet_id" {
  description = "ID of the first public subnet"
  value       = aws_subnet.public_1.id
}

# All Public Subnet IDs
output "public_subnet_ids" {
  description = "IDs of both public subnets"
  value = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]
}

# Private Subnet IDs (RDS)
output "private_subnet_ids" {
  description = "IDs of both private subnets"
  value = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]
}

# Internet Gateway ID
output "internet_gateway_id" {
  value = aws_internet_gateway.gw.id
}

# NAT Gateway ID
output "nat_gateway_id" {
  value = aws_nat_gateway.nat.id
}
