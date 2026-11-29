variable "bucket_name" {
  type        = string
  default     = null
  description = "Exact name for the S3 bucket. Mutually exclusive with `bucket_name_prefix`. If neither is set, `bucket_name_prefix` defaults to \"tf-static-site-\"."
}

variable "bucket_name_prefix" {
  type        = string
  default     = null
  description = "Prefix used to generate a unique bucket name (via the provider's `bucket_prefix` argument). Mutually exclusive with `bucket_name`; ignored if `bucket_name` is set."

  validation {
    condition     = !(var.bucket_name != null && var.bucket_name_prefix != null)
    error_message = "Set only one of `bucket_name` or `bucket_name_prefix`, not both."
  }
}

variable "force_destroy" {
  type        = bool
  default     = false
  description = "Allow the bucket to be destroyed while it still contains objects."
}

variable "enable_versioning" {
  type        = bool
  default     = false
  description = "Enable S3 bucket versioning."
}

variable "index_document" {
  type        = string
  default     = "index.html"
  description = "Object key served as the site's default root object (e.g. index.html)."
}

variable "error_document" {
  type        = string
  default     = "error.html"
  description = "Object key served for missing objects when `spa_mode` is false. Ignored when `spa_mode` is true."
}

variable "spa_mode" {
  type        = bool
  default     = false
  description = "Serve `index_document` with a 200 for missing paths (403/404), for single-page apps with client-side routing. When false, missing paths serve `error_document` with a 404."
}

variable "price_class" {
  type        = string
  default     = "PriceClass_100"
  description = "CloudFront price class controlling which edge locations are used. One of PriceClass_100, PriceClass_200, PriceClass_All."

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.price_class)
    error_message = "price_class must be one of: PriceClass_100, PriceClass_200, PriceClass_All."
  }
}

variable "minimum_protocol_version" {
  type        = string
  default     = "TLSv1.2_2021"
  description = "Minimum TLS protocol version CloudFront accepts from viewers when a custom domain/certificate is in use."
}

variable "domain_name" {
  type        = string
  default     = null
  description = "Primary custom domain for the site (e.g. \"www.example.com\"). Leave null to use only the default *.cloudfront.net domain."

  validation {
    condition     = var.domain_name == null || (var.route53_zone_id != null || var.acm_certificate_arn != null)
    error_message = "When domain_name is set, also set either route53_zone_id (so the module can request/validate a certificate) or acm_certificate_arn (to bring your own)."
  }
}

variable "alternate_domain_names" {
  type        = list(string)
  default     = []
  description = "Additional domains the certificate and distribution should serve, e.g. [\"example.com\"] alongside a primary \"www.example.com\". Ignored if domain_name is null. Only domain_name gets a managed Route 53 record; create DNS records for the others yourself."
}

variable "route53_zone_id" {
  type        = string
  default     = null
  description = "Route 53 hosted zone ID used for (a) ACM DNS validation records when the module manages the certificate, and (b) the site's alias record, when create_dns_record is true. Leave null if you manage DNS elsewhere."
}

variable "create_dns_record" {
  type        = bool
  default     = true
  description = "Whether to create a Route 53 alias record pointing domain_name at the CloudFront distribution. Only takes effect when route53_zone_id is set."
}

variable "acm_certificate_arn" {
  type        = string
  default     = null
  description = "ARN of an existing ACM certificate in us-east-1 to use instead of having the module request one. Required if domain_name is set and route53_zone_id is null."
}

variable "web_acl_id" {
  type        = string
  default     = null
  description = "ARN of an existing WAFv2 web ACL to associate with the CloudFront distribution. The module does not create a WAF; pass an existing ACL's ARN if you want one attached."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to all resources that support tagging."
}
