# S3 Bucket ARN
output "bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.website3.arn
}

# IAM Role Name
output "iam_role_name" {
  description = "IAM role name"
  value       = aws_iam_role.ec2_role.name
}

# IAM Instance Profile Name
output "instance_profile_name" {
  description = "EC2 IAM instance profile name"
  value       = aws_iam_instance_profile.ec2_profile.name
}
