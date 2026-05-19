# -----------------------------
# Latest Amazon Linux 2023 AMI
# -----------------------------

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["137112412989"] # Amazon Linux AMI owner ID

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}


# -----------------------------
# Bastion Host in Public Subnet
# -----------------------------

resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  associate_public_ip_address = true

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-bastion-host"
    Role = "bastion"
  })
}


# -----------------------------
# Private Backend EC2 Instance
# -----------------------------

resource "aws_instance" "private_ec2" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private.id
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.private_ec2.id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.private_ec2.name

  user_data = file("${path.module}/../scripts/user-data.sh")

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-ec2"
    Role = "private-backend"
  })
}