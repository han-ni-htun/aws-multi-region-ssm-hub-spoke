# Return the EC2 instance IDs from both Spoke VPCs.
output "instance_ids" {
  description = "Private EC2 instance IDs"

  value = {
    for name, instance in aws_instance.private :
    name => instance.id
  }
}

# Return the regional S3 bucket name for download testing.
output "bucket_name" {
  description = "Private S3 bucket name"
  value       = aws_s3_bucket.lab.id
}