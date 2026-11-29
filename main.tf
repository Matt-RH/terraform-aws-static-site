locals {
  domain_names      = var.domain_name != null ? concat([var.domain_name], var.alternate_domain_names) : []
  has_custom_domain = length(local.domain_names) > 0
  origin_id         = "s3-origin"

  manage_acm_certificate = var.domain_name != null && var.route53_zone_id != null && var.acm_certificate_arn == null
  certificate_arn        = local.manage_acm_certificate ? aws_acm_certificate_validation.this[0].certificate_arn : var.acm_certificate_arn

  manage_dns_record = var.domain_name != null && var.route53_zone_id != null && var.create_dns_record

  site_url = local.has_custom_domain ? "https://${var.domain_name}" : "https://${aws_cloudfront_distribution.this.domain_name}"
}
