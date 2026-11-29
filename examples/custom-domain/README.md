# Custom domain example

Deploys the module with a custom domain backed by a module-managed ACM
certificate and Route 53 alias records, plus SPA mode enabled (403/404 ->
index.html).

Requires a domain you control and an existing Route 53 hosted zone for it.
Pass both as variables (or put them in a `terraform.tfvars` file, which is
gitignored):

```sh
terraform init
terraform apply \
  -var domain_name=www.example.com \
  -var route53_zone_id=Z0123456789ABCDEFGHIJ
```
