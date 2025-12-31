# terraform {
#   backend "s3" {
#     bucket         = "coloredcow-devops-aws-bucket"
#     key            = "ec2-office-hours-scheduler/terraform.tfstate"
#     region         = "ap-south-1"
#     profile        = "coloredcow"
#     dynamodb_table = "terraform-locks"
#     encrypt        = true
#   }
# }

terraform {
  backend "s3" {}
}