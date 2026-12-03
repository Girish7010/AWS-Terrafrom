variable "aws_region" {
  description = "AWS region for the bucket"
  type        = string
  default     = "us-east-1"
}

variable "bucket_prefix" {
  description = "Bucket name prefix. A random suffix is added so the name is always globally unique."
  type        = string
  default     = "my-static-site"
}

variable "site_dir" {
  description = "Folder whose files get uploaded to the bucket"
  type        = string
  default     = "site"
}
