# Retrieve the available Availability Zones in the selected AWS region.
data "aws_availability_zones" "available" {
  state = "available"
}

# Create one private subnet in each Hub and Spoke VPC.
resource "aws_subnet" "private" {
  for_each = var.vpc_cidrs

  # Associate each subnet with its corresponding VPC.
  vpc_id = aws_vpc.this[each.key].id

  # Calculate a /24 subnet from the /16 VPC CIDR.
  # 8 = additional network bits (16 + 8 = 24).
  # 1 = subnet index, starting from zero.
  # Example: 10.20.0.0/16 becomes 10.20.1.0/24.
  cidr_block = cidrsubnet(each.value, 8, 1)

  # Use the first available AZ for this single-AZ lab deployment.
  availability_zone = data.aws_availability_zones.available.names[0]

  # Prevent EC2 instances from automatically receiving public IP addresses.
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.region_name}-${each.key}-private-subnet"
  }
}