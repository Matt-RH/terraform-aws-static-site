mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"
}

variables {
  bucket_name_prefix = "tf-static-site-test-"
}

run "plan_with_defaults" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = aws_s3_bucket.this.bucket_prefix == "tf-static-site-test-"
    error_message = "Bucket should use the provided bucket_name_prefix"
  }

  assert {
    condition     = aws_cloudfront_distribution.this.enabled == true
    error_message = "CloudFront distribution should be enabled"
  }

  assert {
    condition     = length(aws_cloudfront_distribution.this.custom_error_response) == 1
    error_message = "Non-SPA mode should configure exactly one custom error response (403 -> error_document)"
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls == true
    error_message = "Public access must be blocked on the origin bucket"
  }
}
