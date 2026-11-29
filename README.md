# terraform-aws-static-site

Terraform module that deploys a static website on AWS using a private S3
bucket as the origin behind a CloudFront distribution (Origin Access
Control, not the legacy OAI). HTTPS is handled by CloudFront; a custom
domain is optional, and when used can be backed by a module-managed ACM
certificate + Route 53 records, or by a certificate you already own.

## Architecture

```
viewer -> CloudFront (OAC) -> S3 (private, all public access blocked)
                |
                +-- optional: ACM certificate (us-east-1) + Route 53 records
```

## Usage

```hcl
provider "aws" {
  region = "us-west-2"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "static_site" {
  source  = "Matt-RH/static-site/aws"
  version = "~> 0.1"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  bucket_name_prefix = "my-site-"
}
```

CloudFront requires ACM certificates to live in `us-east-1`, wherever the rest
of your infrastructure is. Because Terraform resolves a module's provider
requirements statically, **every caller must pass an `aws.us_east_1` provider
alias**, even when not using a custom domain.

See [`examples/`](./examples) for complete, runnable configurations.

## Custom domain

```hcl
module "static_site" {
  source  = "Matt-RH/static-site/aws"
  version = "~> 0.1"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  bucket_name     = "www-example-com"
  domain_name     = "www.example.com"
  route53_zone_id = "Z0123456789ABCDEFGHIJ"
}
```

There are two ways to set it up:

- Set `domain_name` + `route53_zone_id` to have the module request and
  DNS-validate an ACM certificate and manage the site's Route 53 alias
  records automatically.
- Set `domain_name` + `acm_certificate_arn` to bring your own certificate
  (for example, if DNS lives outside Route 53). Set `route53_zone_id` too if
  you still want the module to manage the alias records in a Route 53 zone you
  own; otherwise create that record yourself.

## SPA mode

Single-page apps with client-side routing need the server to return
`index.html` for paths that don't exist as files. With `spa_mode = true`,
CloudFront serves `index_document` with a 200 for any 403/404 from the origin.
This includes missing asset files: a missing `/assets/app.js` returns the HTML
page instead of a 404. With `spa_mode = false` (the default), missing paths
serve `error_document` with a 404.

## Deploying content

The module only provisions infrastructure; it never uploads site content.
Expose the module's `bucket_id` and `cloudfront_distribution_id` outputs from
your root configuration, then sync your files and invalidate the cache:

```sh
aws s3 sync ./site "s3://$(terraform output -raw bucket_id)" --delete
aws cloudfront create-invalidation \
  --distribution-id "$(terraform output -raw cloudfront_distribution_id)" \
  --paths "/*"
```

## Bucket naming

Set exactly one of `bucket_name` (an exact name) or `bucket_name_prefix` (AWS
generates a unique suffix). If neither is set, the module defaults to
`bucket_name_prefix = "tf-static-site-"`.

## Testing

This module ships a `terraform test` suite under [`tests/`](./tests) that
runs entirely against a mocked provider (`mock_provider "aws" {}`). No AWS
credentials or real resources are required:

```sh
terraform test
```

## Versioning

This module follows [Semantic Versioning](https://semver.org/). Release
tags are `vMAJOR.MINOR.PATCH`. While the module is `0.x`, a breaking change
may land as a minor bump rather than a major one, per SemVer's pre-1.0
provision. Check [CHANGELOG.md](./CHANGELOG.md) for what changed in any
given release before upgrading.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_acm_certificate.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_cloudfront_distribution.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution) | resource |
| [aws_cloudfront_origin_access_control.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_origin_access_control) | resource |
| [aws_route53_record.cert_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.site_a](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.site_aaaa](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_ownership_controls.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_cloudfront_cache_policy.caching_optimized](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_cache_policy) | data source |
| [aws_cloudfront_origin_request_policy.cors_s3_origin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_origin_request_policy) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_acm_certificate_arn"></a> [acm\_certificate\_arn](#input\_acm\_certificate\_arn) | ARN of an existing ACM certificate in us-east-1 to use instead of having the module request one. Required if domain\_name is set and route53\_zone\_id is null. | `string` | `null` | no |
| <a name="input_alternate_domain_names"></a> [alternate\_domain\_names](#input\_alternate\_domain\_names) | Additional domains the certificate and distribution should serve, e.g. ["example.com"] alongside a primary "www.example.com". Ignored if domain\_name is null. Only domain\_name gets a managed Route 53 record; create DNS records for the others yourself. | `list(string)` | `[]` | no |
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | Exact name for the S3 bucket. Mutually exclusive with `bucket_name_prefix`. If neither is set, `bucket_name_prefix` defaults to "tf-static-site-". | `string` | `null` | no |
| <a name="input_bucket_name_prefix"></a> [bucket\_name\_prefix](#input\_bucket\_name\_prefix) | Prefix used to generate a unique bucket name (via the provider's `bucket_prefix` argument). Mutually exclusive with `bucket_name`; ignored if `bucket_name` is set. | `string` | `null` | no |
| <a name="input_create_dns_record"></a> [create\_dns\_record](#input\_create\_dns\_record) | Whether to create a Route 53 alias record pointing domain\_name at the CloudFront distribution. Only takes effect when route53\_zone\_id is set. | `bool` | `true` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | Primary custom domain for the site (e.g. "www.example.com"). Leave null to use only the default *.cloudfront.net domain. | `string` | `null` | no |
| <a name="input_enable_versioning"></a> [enable\_versioning](#input\_enable\_versioning) | Enable S3 bucket versioning. | `bool` | `false` | no |
| <a name="input_error_document"></a> [error\_document](#input\_error\_document) | Object key served for missing objects when `spa_mode` is false. Ignored when `spa_mode` is true. | `string` | `"error.html"` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Allow the bucket to be destroyed while it still contains objects. | `bool` | `false` | no |
| <a name="input_index_document"></a> [index\_document](#input\_index\_document) | Object key served as the site's default root object (e.g. index.html). | `string` | `"index.html"` | no |
| <a name="input_minimum_protocol_version"></a> [minimum\_protocol\_version](#input\_minimum\_protocol\_version) | Minimum TLS protocol version CloudFront accepts from viewers when a custom domain/certificate is in use. | `string` | `"TLSv1.2_2021"` | no |
| <a name="input_price_class"></a> [price\_class](#input\_price\_class) | CloudFront price class controlling which edge locations are used. One of PriceClass\_100, PriceClass\_200, PriceClass\_All. | `string` | `"PriceClass_100"` | no |
| <a name="input_route53_zone_id"></a> [route53\_zone\_id](#input\_route53\_zone\_id) | Route 53 hosted zone ID used for (a) ACM DNS validation records when the module manages the certificate, and (b) the site's alias record, when create\_dns\_record is true. Leave null if you manage DNS elsewhere. | `string` | `null` | no |
| <a name="input_spa_mode"></a> [spa\_mode](#input\_spa\_mode) | Serve `index_document` with a 200 for missing paths (403/404), for single-page apps with client-side routing. When false, missing paths serve `error_document` with a 404. | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to all resources that support tagging. | `map(string)` | `{}` | no |
| <a name="input_web_acl_id"></a> [web\_acl\_id](#input\_web\_acl\_id) | ARN of an existing WAFv2 web ACL to associate with the CloudFront distribution. The module does not create a WAF; pass an existing ACL's ARN if you want one attached. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_arn"></a> [bucket\_arn](#output\_bucket\_arn) | ARN of the S3 bucket. |
| <a name="output_bucket_id"></a> [bucket\_id](#output\_bucket\_id) | Name of the S3 bucket used as the CloudFront origin. |
| <a name="output_bucket_regional_domain_name"></a> [bucket\_regional\_domain\_name](#output\_bucket\_regional\_domain\_name) | Regional domain name of the S3 bucket (used as the CloudFront origin domain). |
| <a name="output_certificate_arn"></a> [certificate\_arn](#output\_certificate\_arn) | ARN of the ACM certificate in use (module-managed or supplied), or null if no custom domain is configured. |
| <a name="output_cloudfront_distribution_arn"></a> [cloudfront\_distribution\_arn](#output\_cloudfront\_distribution\_arn) | ARN of the CloudFront distribution. |
| <a name="output_cloudfront_distribution_id"></a> [cloudfront\_distribution\_id](#output\_cloudfront\_distribution\_id) | ID of the CloudFront distribution. Needed for cache invalidations in deployment pipelines. |
| <a name="output_cloudfront_domain_name"></a> [cloudfront\_domain\_name](#output\_cloudfront\_domain\_name) | Default *.cloudfront.net domain name for the distribution. |
| <a name="output_site_url"></a> [site\_url](#output\_site\_url) | Public HTTPS URL for the site: the custom domain if configured, otherwise the CloudFront default domain. |
<!-- END_TF_DOCS -->

## License

Apache 2.0, see [LICENSE](./LICENSE).
