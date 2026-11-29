mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"
}

variables {
  bucket_name_prefix = "tf-static-site-spa-"
  spa_mode           = true
}

run "spa_error_responses" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = length(aws_cloudfront_distribution.this.custom_error_response) == 2
    error_message = "SPA mode should configure two custom error responses (403 and 404 -> index_document)"
  }
}
