variable "s3_bucket" {
  description = "Gives the names for the source and target buckets, also lets is used in a meta-argument to generate as many buckets as names"
  type        = map(string)
  default = {
    "source_bucket" = "jae-alpha"
    "target_bucket" = "jae-beta"
  }
}

locals {
  bucket_tags = {
    for name, value in var.s3_bucket : name => {

      Name        = "${name}"
      Environment = "Test"
    }
  }
}

