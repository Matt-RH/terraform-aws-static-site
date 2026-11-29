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

# The module needs an aliased us-east-1 provider (used for ACM certificates),
# even when no custom domain is configured.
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

  bucket_name_prefix = "tf-static-site-basic-"

  tags = {
    Example = "basic"
  }
}
