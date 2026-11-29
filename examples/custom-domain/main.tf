terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "static_site" {
  source = "../.."

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  bucket_name_prefix = "tf-static-site-custom-domain-"
  domain_name        = var.domain_name
  route53_zone_id    = var.route53_zone_id
  spa_mode           = true

  tags = {
    Example = "custom-domain"
  }
}
