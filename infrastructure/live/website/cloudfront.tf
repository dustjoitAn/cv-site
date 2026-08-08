resource "aws_cloudfront_origin_access_control" "cv" {
  name                              = "${var.domain_name}-cv-oac"
  description                       = "OAC for ${var.domain_name} CV S3 origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "cv" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CV site for ${var.domain_name}"
  default_root_object = "cv.pdf"
  price_class         = "PriceClass_100"
  aliases             = [var.domain_name]
  http_version        = "http2and3"

  origin {
    domain_name              = aws_s3_bucket.cv.bucket_regional_domain_name
    origin_id                = "s3-cv"
    origin_access_control_id = aws_cloudfront_origin_access_control.cv.id
  }

  default_cache_behavior {
    target_origin_id       = "s3-cv"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.cv.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  depends_on = [aws_s3_bucket_public_access_block.cv]
}
