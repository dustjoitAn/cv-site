output "website_url" {
  description = "HTTPS URL of the CV website."
  value       = "https://${var.domain_name}"
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name."
  value       = aws_cloudfront_distribution.cv.domain_name
}

output "s3_bucket_name" {
  description = "Name of the private S3 bucket storing the CV."
  value       = aws_s3_bucket.cv.id
}
