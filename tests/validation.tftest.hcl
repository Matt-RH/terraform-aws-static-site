mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"
}

run "domain_without_zone_or_cert_fails" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    bucket_name_prefix = "tf-static-site-invalid-"
    domain_name        = "www.example.com"
  }

  expect_failures = [
    var.domain_name,
  ]
}

run "conflicting_bucket_name_and_prefix_fails" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    bucket_name        = "explicit-name"
    bucket_name_prefix = "also-set-"
  }

  expect_failures = [
    var.bucket_name_prefix,
  ]
}

run "invalid_price_class_fails" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    bucket_name_prefix = "tf-static-site-invalid-price-"
    price_class        = "PriceClass_Bogus"
  }

  expect_failures = [
    var.price_class,
  ]
}
