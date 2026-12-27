# Create a private S3 bucket for connectivity testing.
resource "aws_s3_bucket" "lab" {
  # Generate a globally unique bucket name using this prefix.
  bucket_prefix = "han-${var.region_name}-ssm-"

  # Prevent accidental deletion of a bucket containing
  # unmanaged objects.
  force_destroy = false

  tags = {
    Name = "${var.region_name}-ssm-bucket"
  }
}

# Block all forms of public access to the S3 bucket.
resource "aws_s3_bucket_public_access_block" "lab" {
  bucket = aws_s3_bucket.lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Explicitly configure server-side encryption for stored objects.
resource "aws_s3_bucket_server_side_encryption_configuration" "lab" {
  bucket = aws_s3_bucket.lab.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Upload a sample text file to verify private S3 connectivity.
resource "aws_s3_object" "test_file" {
  bucket = aws_s3_bucket.lab.id
  key    = "Han.txt"

  content      = "Hello from Han's ${var.region_name} private S3 bucket!"
  content_type = "text/plain"

  # Upload the object after security settings are configured.
  depends_on = [
    aws_s3_bucket_public_access_block.lab,
    aws_s3_bucket_server_side_encryption_configuration.lab
  ]
}