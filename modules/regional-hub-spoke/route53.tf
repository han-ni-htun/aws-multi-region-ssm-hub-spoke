# Create one private hosted zone for each interface endpoint service.
resource "aws_route53_zone" "private" {
  for_each = local.endpoint_services

  # Generate the standard regional AWS service DNS name.
  # Example: ssm.ap-northeast-1.amazonaws.com
  name = "${each.key}.${data.aws_region.current.region}.amazonaws.com"

  # Associate the private hosted zone with the Hub VPC.
  vpc {
    vpc_id = aws_vpc.this["hub"].id
  }

  # Allow Spoke VPC-1 to resolve records in this hosted zone.
  vpc {
    vpc_id = aws_vpc.this["spoke1"].id
  }

  # Allow Spoke VPC-2 to resolve records in this hosted zone.
  vpc {
    vpc_id = aws_vpc.this["spoke2"].id
  }

  tags = {
    Name = "${var.region_name}-${each.key}-phz"
  }
}

# Create an A Alias record in each private hosted zone.
# This maps the standard AWS service DNS name
# to the corresponding centralized interface endpoint.
resource "aws_route53_record" "endpoint" {
  for_each = local.endpoint_services

  # Select the corresponding private hosted zone.
  zone_id = aws_route53_zone.private[each.key].zone_id

  # Use the hosted zone name as the DNS record name.
  name = aws_route53_zone.private[each.key].name
  type = "A"

  alias {
    # Reference the regional DNS name of the interface endpoint.
    name = aws_vpc_endpoint.interface[each.key].dns_entry[0].dns_name

    # Reference the AWS-managed hosted zone ID of the endpoint.
    zone_id = aws_vpc_endpoint.interface[each.key].dns_entry[0].hosted_zone_id

    # We are not using Route 53 health-based routing in this lab.
    evaluate_target_health = false
  }
}

# Create a wildcard Alias record for regional S3 bucket hostnames.
# Example: my-bucket.s3.ap-northeast-1.amazonaws.com
resource "aws_route53_record" "s3_wildcard" {
  zone_id = aws_route53_zone.private["s3"].zone_id

  name = "*.${aws_route53_zone.private["s3"].name}"
  type = "A"

  alias {
    # Route regional S3 bucket requests to the S3 interface endpoint.
    name = aws_vpc_endpoint.interface["s3"].dns_entry[0].dns_name

    zone_id = aws_vpc_endpoint.interface["s3"].dns_entry[0].hosted_zone_id

    evaluate_target_health = false
  }
}