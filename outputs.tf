output "bucket_id" {
  description = "Name of the S3 bucket used as the CloudFront origin."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket."
  value       = aws_s3_bucket.this.arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket (used as the CloudFront origin domain)."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution. Needed for cache invalidations in deployment pipelines."
  value       = aws_cloudfront_distribution.this.id
}

output "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.arn
}

output "cloudfront_domain_name" {
  description = "Default *.cloudfront.net domain name for the distribution."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "certificate_arn" {
  description = "ARN of the ACM certificate in use (module-managed or supplied), or null if no custom domain is configured."
  value       = local.has_custom_domain ? local.certificate_arn : null
}

output "site_url" {
  description = "Public HTTPS URL for the site: the custom domain if configured, otherwise the CloudFront default domain."
  value       = local.site_url
}
