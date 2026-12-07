variable "engine" {
  description = "rds engine"
  type        = string
}

variable "instance_class" {
  description = "rds instance class"
  type        = string
}

variable "username" {
  description = "rds username"
  type        = string
}

variable "password" {
  description = "rds password"
  type        = string
}

variable "allocated_storage" {
  description = "rds storage"
  type        = string
}

variable "skip_final_snapshot" {
  description = "skip_final_snapshot"
  type        = bool
}

variable "vpc_id" {
  description = "vpc id "
  type        = string
}

variable "subnet_ids" {
  description = "rds subnet ids "
  type        = list(string)
}

variable "ec2_security_group_id" {
  description = "ec2 security group"
  type        = string
}

