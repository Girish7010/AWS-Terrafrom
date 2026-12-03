resource "random_id" "suffix" {
  byte_length = 3
}

resource "aws_s3_bucket" "site" {
  bucket        = "${var.bucket_prefix}-${random_id.suffix.hex}"
  force_destroy = true # lets `terraform destroy` delete the bucket even with files in it
}

# Allow a public bucket policy (needed for S3 website hosting)
resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

# Anyone can read (GET) files - that's what a public website needs. No ACLs required.
resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.site.id

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadGetObject"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.site.arn}/*"
    }]
  })

  depends_on = [aws_s3_bucket_public_access_block.site]
}

resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# Upload every file in site/ automatically - just drop new files in the folder.
locals {
  mime_types = {
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    json = "application/json"
    png  = "image/png"
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    gif  = "image/gif"
    svg  = "image/svg+xml"
    ico  = "image/x-icon"
    txt  = "text/plain"
  }
  site_path = "${path.module}/${var.site_dir}"
}

resource "aws_s3_object" "files" {
  for_each = fileset(local.site_path, "**")

  bucket       = aws_s3_bucket.site.id
  key          = each.value
  source       = "${local.site_path}/${each.value}"
  etag         = filemd5("${local.site_path}/${each.value}") # re-upload when the file changes
  content_type = lookup(local.mime_types, lower(element(reverse(split(".", each.value)), 0)), "application/octet-stream")
}
