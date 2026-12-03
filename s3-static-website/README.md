# S3 static website

Hosts everything in `site/` as a public website on S3.

```bash
cd s3-static-website
terraform init
terraform apply        # prints website_url at the end
terraform destroy      # removes bucket + files
```

To change the site, edit or add files in `site/` and run `terraform apply` again.
Only changed files are re-uploaded.
