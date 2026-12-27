# Create a shared security group for all interface endpoints
# in the Hub VPC.
resource "aws_security_group" "endpoints" {
  name        = "${var.region_name}-endpoint-sg"
  description = "Allow HTTPS access from Spoke private subnets"
  vpc_id      = aws_vpc.this["hub"].id

  tags = {
    Name = "${var.region_name}-endpoint-sg"
  }
}

# Allow HTTPS connections from each Spoke private subnet
# to the centralized interface endpoints.
resource "aws_vpc_security_group_ingress_rule" "endpoint_https" {
  for_each = local.spoke_names

  security_group_id = aws_security_group.endpoints.id

  # Allow traffic only from the corresponding Spoke subnet.
  cidr_ipv4 = aws_subnet.private[each.key].cidr_block

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  description = "Allow HTTPS from ${each.key}"
}

# Create one EC2 security group in each Spoke VPC.
# No inbound rules are required for Session Manager.
resource "aws_security_group" "ec2" {
  for_each = local.spoke_names

  name        = "${var.region_name}-${each.key}-ec2-sg"
  description = "Security group for private EC2 instances"
  vpc_id      = aws_vpc.this[each.key].id

  tags = {
    Name = "${var.region_name}-${each.key}-ec2-sg"
  }
}

# Allow EC2 instances to initiate HTTPS connections
# only to the Hub private subnet hosting the VPC endpoints.
resource "aws_vpc_security_group_egress_rule" "ec2_https" {
  for_each = local.spoke_names

  security_group_id = aws_security_group.ec2[each.key].id

  # Restrict outbound traffic to the Hub private subnet.
  cidr_ipv4 = aws_subnet.private["hub"].cidr_block

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  description = "Allow HTTPS to Hub VPC endpoints"
}