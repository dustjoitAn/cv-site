variable "domain_name" {
  description = "Root domain name for the CV website (must match an existing Route 53 public hosted zone)."
  type        = string
}

variable "aws_region" {
  description = "AWS region for regional resources (S3, etc.). CloudFront ACM certificates remain in us-east-1."
  type        = string
  default     = "eu-central-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for the private CV object."
  type        = string
}

variable "cv_file" {
  description = "Local path to the CV PDF to upload (relative to this Terraform root)."
  type        = string
  default     = "../../../assets/cv.pdf"
}
