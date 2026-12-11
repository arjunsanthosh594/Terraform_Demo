output "ec2_public_ip" {
  description = "EC2 Public IP Address"
  value       = module.EC2.public_ip
}
