variable "region" {
  type = string 
}

#ec2
variable "ami" {
 type = string 
}

variable "instance_type" {
 type = string 
}

variable "instance_name" {
 type = string 
}

variable "key_name" {
 type = string 
}

#S3
variable "bucket" {
 type = string 
}

#RDS
variable "engine" {
 type = string 
}

variable "username" {
 type = string 
}

variable "password" {
 type = string 
}

variable "instance_class" {
 type = string 
}

variable "allocated_storage" {
 type = string 
}

variable "skip_final_snapshot" {
 type = bool
}

