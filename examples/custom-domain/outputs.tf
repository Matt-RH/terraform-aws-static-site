output "site_url" {
  description = "URL the site is served from."
  value       = module.static_site.site_url
}

output "bucket_id" {
  description = "Name of the S3 bucket to upload site content to."
  value       = module.static_site.bucket_id
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution, used for cache invalidations."
  value       = module.static_site.cloudfront_distribution_id
}

output "certificate_arn" {
  description = "ARN of the ACM certificate attached to the distribution."
  value       = module.static_site.certificate_arn
}
