provider "aws" {
  region = var.aws_region
}

# CloudFront custom certificates must be requested in us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
