mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"

  mock_resource "aws_acm_certificate" {
    defaults = {
      arn = "arn:aws:acm:us-east-1:123456789012:certificate/mock"
      domain_validation_options = [
        {
          domain_name           = "www.example.com"
          resource_record_name  = "_abc123.www.example.com."
          resource_record_type  = "CNAME"
          resource_record_value = "_def456.acm-validations.aws."
        }
      ]
    }
  }
}

variables {
  domain_name     = "www.example.com"
  route53_zone_id = "Z0123456789ABCDEFGHIJ"
}

# The mock provider cannot know the certificate's validation records at plan
# time, so create the certificate first and plan the rest against it.
run "certificate_is_requested" {
  command = apply

  plan_options {
    target = [aws_acm_certificate.this[0]]
  }

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = length(aws_acm_certificate.this) == 1
    error_message = "A certificate should be requested"
  }
}

run "domain_with_zone_manages_certificate_and_dns" {
  command = apply

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = length(aws_route53_record.cert_validation) == 1
    error_message = "One validation record should be created for the domain"
  }

  assert {
    condition     = length(aws_acm_certificate_validation.this) == 1
    error_message = "The certificate validation should be created"
  }

  assert {
    condition     = length(aws_route53_record.site_a) == 1 && length(aws_route53_record.site_aaaa) == 1
    error_message = "A and AAAA alias records should be created"
  }

  assert {
    condition     = contains(aws_cloudfront_distribution.this.aliases, "www.example.com")
    error_message = "The distribution should serve the custom domain"
  }

  assert {
    condition     = one(aws_cloudfront_distribution.this.viewer_certificate).acm_certificate_arn == aws_acm_certificate_validation.this[0].certificate_arn
    error_message = "The distribution should use the module-managed certificate"
  }
}
