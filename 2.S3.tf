resource "time_static" "example" {}

resource "aws_s3_bucket" "lambda_thumbnail" {
  for_each = var.s3_bucket

  bucket = "${var.s3_bucket[each.key]}-${formatdate("ssmmDDMMYYYY", time_static.example.rfc3339)}"

  tags = local.bucket_tags[each.key]
}

resource "aws_s3_bucket_public_access_block" "example" {
  for_each = aws_s3_bucket.lambda_thumbnail

  bucket = aws_s3_bucket.lambda_thumbnail[each.key].id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}