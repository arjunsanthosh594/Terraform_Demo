output "security_group_id" {
  description = "EC2 security group ID"
  value       = aws_security_group.ec2_sg.id
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.website1.id
}

output "public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.website1.public_ip
}
