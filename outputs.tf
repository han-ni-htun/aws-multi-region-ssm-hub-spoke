# Display the Tokyo EC2 instance IDs.
output "tokyo_instance_ids" {
  value = module.tokyo.instance_ids
}

# Display the Tokyo S3 bucket name.
output "tokyo_bucket_name" {
  value = module.tokyo.bucket_name
}

# Display the Singapore EC2 instance IDs.
output "singapore_instance_ids" {
  value = module.singapore.instance_ids
}

# Display the Singapore S3 bucket name.
output "singapore_bucket_name" {
  value = module.singapore.bucket_name
}

# Display the Ireland EC2 instance IDs.
output "ireland_instance_ids" {
  value = module.ireland.instance_ids
}

# Display the Ireland S3 bucket name.
output "ireland_bucket_name" {
  value = module.ireland.bucket_name
}