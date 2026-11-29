resource "aws_cloudfront_origin_access_control" "this" {
  name                              = aws_s3_bucket.this.id
  description                       = "OAC for the static site S3 origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_origin_request_policy" "cors_s3_origin" {
  name = "Managed-CORS-S3Origin"
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = var.index_document
  price_class         = var.price_class
  aliases             = local.domain_names
  web_acl_id          = var.web_acl_id
  tags                = var.tags

  origin {
    domain_name              = aws_s3_bucket.this.bucket_regional_domain_name
    origin_id                = local.origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.this.id
  }

  default_cache_behavior {
    allowed_methods          = ["GET", "HEAD"]
    cached_methods           = ["GET", "HEAD"]
    target_origin_id         = local.origin_id
    viewer_protocol_policy   = "redirect-to-https"
    compress                 = true
    cache_policy_id          = data.aws_cloudfront_cache_policy.caching_optimized.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.cors_s3_origin.id
  }

  # S3 with OAC returns 403, not 404, for a missing key. Plain sites rewrite it
  # to a 404 served from error_document; SPA sites serve index_document for
  # both 403 and 404 so client-side routing can take over.
  dynamic "custom_error_response" {
    for_each = var.spa_mode ? [403, 404] : [403]
    content {
      error_code            = custom_error_response.value
      response_code         = var.spa_mode ? 200 : 404
      response_page_path    = var.spa_mode ? "/${var.index_document}" : "/${var.error_document}"
      error_caching_min_ttl = 10
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = !local.has_custom_domain
    acm_certificate_arn            = local.has_custom_domain ? local.certificate_arn : null
    ssl_support_method             = local.has_custom_domain ? "sni-only" : null
    minimum_protocol_version       = local.has_custom_domain ? var.minimum_protocol_version : null
  }
}
