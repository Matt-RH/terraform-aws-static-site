mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"
}

run "defaults_use_default_prefix_and_no_versioning" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = aws_s3_bucket.this.bucket_prefix == "tf-static-site-"
    error_message = "The bucket should use the default prefix when no name is given"
  }

  assert {
    condition     = length(aws_s3_bucket_versioning.this) == 0
    error_message = "Versioning should not be configured by default"
  }
}

run "explicit_bucket_name_is_used_as_given" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    bucket_name = "explicit-site-bucket"
  }

  assert {
    condition     = aws_s3_bucket.this.bucket == "explicit-site-bucket"
    error_message = "The bucket should use the exact name provided"
  }
}

run "versioning_can_be_enabled" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  variables {
    enable_versioning = true
  }

  assert {
    condition     = length(aws_s3_bucket_versioning.this) == 1
    error_message = "Versioning should be configured when enabled"
  }

  assert {
    condition     = one(aws_s3_bucket_versioning.this[0].versioning_configuration).status == "Enabled"
    error_message = "Versioning status should be Enabled"
  }
}
