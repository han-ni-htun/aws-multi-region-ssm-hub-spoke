# Retrieve the AWS region from the provider configuration.
# This allows the module to work in Tokyo, Singapore and Ireland.
data "aws_region" "current" {}

# Define the AWS services that require interface VPC endpoints.
locals {
  endpoint_services = toset([
    "ssm",
    "ssmmessages",
    "ec2messages",
    "s3"
  ])
}

# Create centralized interface endpoints in the Hub VPC.
resource "aws_vpc_endpoint" "interface" {
  for_each = local.endpoint_services

  # Deploy all endpoints inside the Hub VPC.
  vpc_id = aws_vpc.this["hub"].id

  # Generate the endpoint service name dynamically.
  # Example: com.amazonaws.ap-northeast-1.ssm
  service_name = "com.amazonaws.${data.aws_region.current.region}.${each.key}"

  # Use Interface endpoints so that Spoke VPCs
  # can access them through VPC peering.
  vpc_endpoint_type = "Interface"

  # Deploy endpoint network interfaces in the Hub private subnet.
  subnet_ids = [
    aws_subnet.private["hub"].id
  ]

  # Attach the shared endpoint security group.
  security_group_ids = [
    aws_security_group.endpoints.id
  ]

  # Disable automatic private DNS.
  # We will create our own Route 53 private hosted zones
  # and associate them with all three VPCs.
  private_dns_enabled = false

  tags = {
    Name = "${var.region_name}-${each.key}-endpoint"
  }
}