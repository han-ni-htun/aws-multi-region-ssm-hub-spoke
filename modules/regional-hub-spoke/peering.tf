# Define the Spoke VPCs that require connectivity to the Hub VPC.
locals {
  spoke_names = toset(["spoke1", "spoke2"])
}

# Create a separate peering connection between the Hub
# and each Spoke VPC within the same AWS region.
resource "aws_vpc_peering_connection" "hub_to_spoke" {
  for_each = local.spoke_names

  # Hub VPC initiates the peering request.
  vpc_id = aws_vpc.this["hub"].id

  # Select the corresponding Spoke VPC as the peer.
  peer_vpc_id = aws_vpc.this[each.key].id

  # Automatically accept the peering request.
  # Valid here because both VPCs are in the same AWS account and region.
  auto_accept = true

  tags = {
    Name = "${var.region_name}-hub-to-${each.key}-peering"
  }
}