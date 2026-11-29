variable "domain_name" {
  type        = string
  description = "Domain the site is served from, e.g. \"www.example.com\". Must be inside the hosted zone below."
}

variable "route53_zone_id" {
  type        = string
  description = "ID of an existing Route 53 hosted zone that contains domain_name."
}
