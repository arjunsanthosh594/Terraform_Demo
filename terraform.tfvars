#EC2 instance
region        = "ap-south-1"
ami           = "ami-02f853b31ccb5871f"
instance_type = "t3.micro"
key_name      = "website-new"
instance_name = "new_website"

#AWS RDS / MYSQL
engine              = "mysql"
instance_class      = "db.t3.micro"
username            = "admin"
password            = "803914057"
allocated_storage   = 20
skip_final_snapshot = true

#S3 BUCKET
bucket = "arjun-terraform-s3-2026-demo-03"
