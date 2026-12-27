# Configure routes from the Hub VPC to each Spoke VPC.
# These routes also allow return traffic from the Hub to the Spokes.
resource "aws_route" "hub_to_spoke" {
  for_each = local.spoke_names

  # Add both routes to the Hub's private route table.
  route_table_id = aws_route_table.private["hub"].id

  # Destination is the corresponding Spoke VPC CIDR.
  destination_cidr_block = var.vpc_cidrs[each.key]

  # Forward traffic through the corresponding peering connection.
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_to_spoke[each.key].id
}

# Configure routes from each Spoke VPC to the Hub VPC.
resource "aws_route" "spoke_to_hub" {
  for_each = local.spoke_names

  # Select the corresponding Spoke's private route table.
  route_table_id = aws_route_table.private[each.key].id

  # Both Spoke VPCs need to reach the Hub VPC CIDR.
  destination_cidr_block = var.vpc_cidrs.hub

  # Forward traffic through the corresponding peering connection.
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_to_spoke[each.key].id
}