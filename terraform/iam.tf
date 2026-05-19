# -----------------------------
# IAM Role for Private EC2
# -----------------------------

resource "aws_iam_role" "private_ec2" {
  name = "${local.name_prefix}-private-ec2-role"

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

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-ec2-role"
  })
}


# -----------------------------
# IAM Policy for Private EC2
# -----------------------------

resource "aws_iam_role_policy" "private_ec2" {
  name = "${local.name_prefix}-private-ec2-policy"
  role = aws_iam_role.private_ec2.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowProjectBucketList"
        Effect = "Allow"

        Action = [
          "s3:ListBucket"
        ]

        Resource = aws_s3_bucket.project.arn
      },
      {
        Sid    = "AllowProjectBucketObjectAccess"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]

        Resource = "${aws_s3_bucket.project.arn}/*"
      },
      {
        Sid    = "AllowEc2ReadOnlyApiValidation"
        Effect = "Allow"

        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeRouteTables",
          "ec2:DescribeVpcEndpoints"
        ]

        Resource = "*"
      }
    ]
  })
}


# -----------------------------
# Instance Profile for Private EC2
# -----------------------------

resource "aws_iam_instance_profile" "private_ec2" {
  name = "${local.name_prefix}-private-ec2-instance-profile"
  role = aws_iam_role.private_ec2.name

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-ec2-instance-profile"
  })
}