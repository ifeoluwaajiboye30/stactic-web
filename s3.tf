
provider "aws" {
  region = "eu-north-1"
}

resource "aws_s3_bucket" "asg_bucket" {
  bucket = "anya2"
}

resource "aws_s3_bucket_public_access_block" "asg_public_access" {
  bucket = aws_s3_bucket.asg_bucket.id

  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.asg_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
  key = "error/index.html"
}
}


locals {
  website_files = fileset("${path.module}/static-website-example", "**")

  content_types = {
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    png  = "image/png"
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    svg  = "image/svg+xml"
    gif  = "image/gif"
    ico  = "image/x-icon"
    webp = "image/webp"
    json = "application/json"
    txt  = "text/plain"
  }
}

resource "aws_s3_object" "static_web" {
  for_each = local.website_files

  bucket = aws_s3_bucket.asg_bucket.id

  key    = each.value
  source = "${path.module}/static-website-example/${each.value}"

  source_hash = filemd5("${path.module}/static-website-example/${each.value}")
  content_type = lookup(
  local.content_types,
  lower(element(reverse(split(".", each.value)), 0)),
  "application/octet-stream"
)
}


resource "aws_s3_bucket_policy" "asg_policy" {
  bucket = aws_s3_bucket.asg_bucket.id

  depends_on = [
    aws_s3_bucket_public_access_block.asg_public_access
  ]

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Sid       = "PublicReadGetObject"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"

      Resource = "${aws_s3_bucket.asg_bucket.arn}/*"
    }]
  })
}

output "website_endpoint" {
  value = aws_s3_bucket_website_configuration.website.website_endpoint
}
