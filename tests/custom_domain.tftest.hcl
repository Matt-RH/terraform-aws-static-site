mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"
}

run "no_domain_creates_no_certificate_or_dns" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = length(aws_acm_certificate.this) == 0
    error_message = "No certificate should be requested without a domain"
  }

  assert {
    condition     = length(aws_route53_record.site_a) == 0 && length(aws_route53_record.site_aaaa) == 0
    error_message = "No DNS records should be created without a domain"
  }

  assert {
    condition     = one(aws_cloudfront_distribution.this.viewer_certificate).cloudfront_default_certificate == true
    error_message = "The default CloudFront certificate should be used without a domain"
  }
}

run "supplied_certificate_is_used_as_given" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    domain_name         = "www.example.com"
    acm_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/supplied"
  }

  assert {
    condition     = length(aws_acm_certificate.this) == 0 && length(aws_route53_record.cert_validation) == 0
    error_message = "No certificate or validation records should be created when one is supplied"
  }

  assert {
    condition     = one(aws_cloudfront_distribution.this.viewer_certificate).acm_certificate_arn == "arn:aws:acm:us-east-1:123456789012:certificate/supplied"
    error_message = "The distribution should use the supplied certificate"
  }

  assert {
    condition     = length(aws_route53_record.site_a) == 0
    error_message = "No DNS records should be created without a hosted zone"
  }
}

run "supplied_certificate_with_zone_still_creates_dns" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    domain_name         = "www.example.com"
    route53_zone_id     = "Z0123456789ABCDEFGHIJ"
    acm_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/supplied"
  }

  assert {
    condition     = length(aws_acm_certificate.this) == 0
    error_message = "No certificate should be requested when one is supplied"
  }

  assert {
    condition     = length(aws_route53_record.site_a) == 1 && length(aws_route53_record.site_aaaa) == 1
    error_message = "A and AAAA alias records should still be created in the supplied zone"
  }
}

run "create_dns_record_false_skips_alias_records" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    domain_name         = "www.example.com"
    route53_zone_id     = "Z0123456789ABCDEFGHIJ"
    acm_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/supplied"
    create_dns_record   = false
  }

  assert {
    condition     = length(aws_route53_record.site_a) == 0 && length(aws_route53_record.site_aaaa) == 0
    error_message = "No alias records should be created when create_dns_record is false"
  }
}
