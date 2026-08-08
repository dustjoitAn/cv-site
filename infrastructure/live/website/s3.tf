resource "aws_s3_bucket" "cv" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_public_access_block" "cv" {
  bucket = aws_s3_bucket.cv.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "cv" {
  bucket = aws_s3_bucket.cv.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cv" {
  bucket = aws_s3_bucket.cv.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "cv" {
  bucket                 = aws_s3_bucket.cv.id
  key                    = "cv.pdf"
  source                 = var.cv_file
  etag                   = filemd5(var.cv_file)
  content_type           = "application/pdf"
  content_disposition    = "inline"
  server_side_encryption = "AES256"
}

data "aws_iam_policy_document" "cv_bucket" {
  statement {
    sid    = "AllowCloudFrontServicePrincipalReadOnly"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.cv.arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.cv.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "cv" {
  bucket = aws_s3_bucket.cv.id
  policy = data.aws_iam_policy_document.cv_bucket.json

  depends_on = [aws_s3_bucket_public_access_block.cv]
}
