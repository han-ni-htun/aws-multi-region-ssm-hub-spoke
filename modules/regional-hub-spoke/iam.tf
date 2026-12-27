# Create an IAM role that can be assumed by EC2 instances.
resource "aws_iam_role" "ec2" {
  name = "han-${var.region_name}-ssm-ec2-role"

  # Trust policy: allow the EC2 service to assume this role.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach the AWS-managed policy required for SSM Agent
# and Session Manager communication.
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Grant limited read-only access to the S3 test file
# and the official regional SSM Agent installation package.
resource "aws_iam_role_policy" "s3_read" {
  name = "s3-private-read"
  role = aws_iam_role.ec2.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["s3:GetObject"]

        Resource = [
          "${aws_s3_bucket.lab.arn}/${aws_s3_object.test_file.key}",
          "arn:aws:s3:::amazon-ssm-${data.aws_region.current.region}/latest/linux_amd64/amazon-ssm-agent.rpm"
        ]

        # Allow downloads only through our S3 interface endpoint.
        Condition = {
          StringEquals = {
            "aws:SourceVpce" = aws_vpc_endpoint.interface["s3"].id
          }
        }
      }
    ]
  })
}

# Create an instance profile to attach the IAM role
# to both private EC2 instances in this region.
resource "aws_iam_instance_profile" "ec2" {
  name = "han-${var.region_name}-ssm-ec2-profile"
  role = aws_iam_role.ec2.name
}