provider "aws" {
  region = "us-east-1"
  profile = "jxcapital-terraform"

  assume_role {
    role_arn = "arn:aws:iam::951032399560:role/OrganizationAccountAccessRole"
  }
}

provider "aws" {
  alias = "route53"
  region = "us-east-1"
  profile = "jxcapital-terraform"

  assume_role {
    role_arn = "arn:aws:iam::888577022052:role/OrganizationAccountAccessRole"
    session_name = "route53"
  }
}
