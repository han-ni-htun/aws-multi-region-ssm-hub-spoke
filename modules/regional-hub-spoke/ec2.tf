# Retrieve the latest standard Amazon Linux 2023 x86_64 AMI ID
# from the AWS public SSM Parameter Store.
# The correct AMI is selected automatically for each region.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Create one private EC2 instance in each Spoke VPC.
resource "aws_instance" "private" {
  for_each = local.spoke_names

  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = "t3.micro"

  # Deploy the instance into its corresponding private subnet.
  subnet_id = aws_subnet.private[each.key].id

  # Assign a predictable private IP address for testing.
  # Example: 10.21.1.201 in the Tokyo Spoke-1 subnet.
  private_ip = cidrhost(
    aws_subnet.private[each.key].cidr_block,
    201
  )

  # Prevent the instance from receiving a public IP address.
  associate_public_ip_address = false

  # Attach the corresponding EC2 security group.
  vpc_security_group_ids = [
    aws_security_group.ec2[each.key].id
  ]

  # Attach the IAM role through the EC2 instance profile.
  iam_instance_profile = aws_iam_instance_profile.ec2.name

  # Require IMDSv2 for instance metadata access.
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # Use an encrypted root EBS volume.
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 10
    encrypted             = true
    delete_on_termination = true
  }

  # Ensure that the preinstalled SSM Agent is enabled and running.
  user_data = <<-EOF
    #!/bin/bash
    systemctl enable --now amazon-ssm-agent
  EOF

  tags = {
    Name = "${var.region_name}-${each.key}-private-ec2"
  }

  # Launch EC2 instances after network routes, DNS records,
  # security rules and IAM policies have been configured.
  depends_on = [
    aws_route.hub_to_spoke,
    aws_route.spoke_to_hub,
    aws_route53_record.endpoint,
    aws_route53_record.s3_wildcard,
    aws_vpc_security_group_ingress_rule.endpoint_https,
    aws_vpc_security_group_egress_rule.ec2_https,
    aws_iam_role_policy_attachment.ssm,
    aws_iam_role_policy.s3_read
  ]
}