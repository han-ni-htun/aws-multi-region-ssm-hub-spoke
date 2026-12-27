# Create one VPC for each entry in the vpc_cidrs variable.
# Each region contains one Hub VPC and two Spoke VPCs.
resource "aws_vpc" "this" {
  for_each = var.vpc_cidrs

  # Assign the corresponding CIDR block to each VPC.
  cidr_block = each.value

  # Enable DNS resolution for private hosted zones and VPC endpoints.
  enable_dns_support = true

  # Enable DNS hostname support required for private DNS on VPC endpoints.
  enable_dns_hostnames = true

  # Generate a unique name based on the region and VPC type.
  tags = {
    Name = "${var.region_name}-${each.key}-vpc"
  }
}