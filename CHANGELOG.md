# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/). While
the module is in `0.x`, breaking changes are called out here and may land in
a minor version bump rather than a major one, per SemVer's pre-1.0 provision.

## [Unreleased]

## [0.1.0] - 2026-11-29

### Added
- Private S3 bucket with public access blocked and server-side encryption,
  served through a CloudFront distribution using Origin Access Control.
- Optional custom domain, with a module-managed ACM certificate and Route 53
  records, or a supplied `acm_certificate_arn`.
- SPA mode (`spa_mode`) for client-side routing.
- Optional bucket versioning, bucket name or name prefix, and WAFv2
  association (`web_acl_id`).
- `terraform test` suite using a mocked provider, so no AWS credentials are
  needed.
- `basic` and `custom-domain` examples.

[Unreleased]: https://github.com/Matt-RH/terraform-aws-static-site/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Matt-RH/terraform-aws-static-site/releases/tag/v0.1.0
