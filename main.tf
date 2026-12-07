#vpc module 
module "VPC" {
  source = "./modules/VPC"
}

#S3 module 
module "S3" {
  source = "./modules/S3"

  bucket = var.bucket
}

#EC2 module
module "EC2" {
  source = "./modules/EC2"

  vpc_id                = module.VPC.vpc_id
  subnet_id             = module.VPC.public_subnet_id
  instance_profile_name = module.S3.instance_profile_name

  ami           = var.ami
  instance_type = var.instance_type
  key_name      = var.key_name
  instance_name = var.instance_name
}

#RDS
module "RDS" {
  source = "./modules/RDS"

  vpc_id                = module.VPC.vpc_id
  subnet_ids            = module.VPC.private_subnet_ids
  ec2_security_group_id = module.EC2.security_group_id

  username            = var.username
  password            = var.password
  engine              = var.engine
  instance_class      = var.instance_class
  allocated_storage   = var.allocated_storage
  skip_final_snapshot = var.skip_final_snapshot
}
