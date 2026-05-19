# -----------------------------
# Project S3 Bucket
# -----------------------------

resource "aws_s3_bucket" "project" {
  bucket = "${local.name_prefix}-demo-${random_id.bucket_suffix.hex}"

  # Lab-friendly setting:
  # Allows Terraform destroy to remove the bucket even if it contains demo objects.
  # Do not use this casually in production.
  force_destroy = true

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-s3-bucket"
  })
}


# -----------------------------
# Block Public Access
# -----------------------------

resource "aws_s3_bucket_public_access_block" "project" {
  bucket = aws_s3_bucket.project.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# -----------------------------
# Bucket Ownership Controls
# -----------------------------

resource "aws_s3_bucket_ownership_controls" "project" {
  bucket = aws_s3_bucket.project.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


# -----------------------------
# Default Server-Side Encryption
# -----------------------------

resource "aws_s3_bucket_server_side_encryption_configuration" "project" {
  bucket = aws_s3_bucket.project.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# -----------------------------
# Sample Object
# -----------------------------

resource "aws_s3_object" "sample_notice" {
  bucket = aws_s3_bucket.project.id
  key    = "sample-admission-files/README.txt"

  content = <<EOF
CloudCampus Secure Access Demo

This bucket contains sample files only.
No real student data is used in this project.

Purpose:
Demonstrate private S3 access from an EC2 instance in a private subnet through an S3 Gateway Endpoint.
EOF

  content_type = "text/plain"

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-sample-notice"
  })
}