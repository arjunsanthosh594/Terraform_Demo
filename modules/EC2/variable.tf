variable "ami" {
  description = "ec2 ami id "
  type        = string
}

variable "instance_type" {
  description = "ec2 instance type"
  type        = string
}

variable "key_name" {
  description = "ec2 keyname "
  type        = string
}

variable "instance_profile_name" {
  description = "instance profile name "
  type        = string
}

variable "subnet_id" {
  description = "subnet id "
  type        = string
}

variable "instance_name" {
  description = "ec2 instance name"
  type        = string
}

variable "vpc_id" {
  description = "vpc id "
  type        = string
}

