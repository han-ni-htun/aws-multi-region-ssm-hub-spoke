# Create a dedicated route table for each Hub and Spoke VPC.
resource "aws_route_table" "private" {
  for_each = var.vpc_cidrs

  # Associate the route table with its corresponding VPC.
  vpc_id = aws_vpc.this[each.key].id

  # No default internet route is configured.
  # VPC peering routes will be added separately.

  tags = {
    Name = "${var.region_name}-${each.key}-private-rt"
  }
}

# Explicitly associate each private subnet with its dedicated route table.
resource "aws_route_table_association" "private" {
  for_each = var.vpc_cidrs

  # Reference the corresponding private subnet.
  subnet_id = aws_subnet.private[each.key].id

  # Reference the corresponding private route table.
  route_table_id = aws_route_table.private[each.key].id
}