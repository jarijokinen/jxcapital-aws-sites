terraform {
  backend "s3" {
    bucket   = "jxcapital-terraform-state"
    key      = "prod-sites/terraform.tfstate"
    encrypt  = true
    dynamodb_table = "jxcapital-terraform-state-lock"
    region   = "us-east-1"
    profile  = "jxcapital-terraform"
    assume_role = {
      role_arn = "arn:aws:iam::337909740395:role/OrganizationAccountAccessRole"
    }
  }
}
