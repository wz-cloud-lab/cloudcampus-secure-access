# -----------------------------
# Bastion Host Security Group
# -----------------------------

resource "aws_security_group" "bastion" {
  name        = "${local.name_prefix}-bastion-sg"
  description = "Security group for the bastion host"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-bastion-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "bastion_ssh_from_my_ip" {
  security_group_id = aws_security_group.bastion.id

  description = "Allow SSH from my public IP"
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
  cidr_ipv4   = var.my_ip
}

resource "aws_vpc_security_group_egress_rule" "bastion_all_outbound" {
  security_group_id = aws_security_group.bastion.id

  description = "Allow all outbound traffic from bastion"
  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}


# -----------------------------
# Private EC2 Security Group
# -----------------------------

resource "aws_security_group" "private_ec2" {
  name        = "${local.name_prefix}-private-ec2-sg"
  description = "Security group for the private backend EC2 instance"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-ec2-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "private_ec2_ssh_from_bastion" {
  security_group_id = aws_security_group.private_ec2.id

  description                  = "Allow SSH from bastion security group"
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
  referenced_security_group_id = aws_security_group.bastion.id
}

resource "aws_vpc_security_group_egress_rule" "private_ec2_all_outbound" {
  security_group_id = aws_security_group.private_ec2.id

  description = "Allow all outbound traffic from private EC2"
  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}


# -----------------------------
# EC2 Interface Endpoint Security Group
# -----------------------------

resource "aws_security_group" "ec2_endpoint" {
  name        = "${local.name_prefix}-ec2-endpoint-sg"
  description = "Security group for EC2 interface endpoint"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ec2-endpoint-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "ec2_endpoint_https_from_private_ec2" {
  security_group_id = aws_security_group.ec2_endpoint.id

  description                  = "Allow HTTPS from private EC2 security group"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.private_ec2.id
}

resource "aws_vpc_security_group_egress_rule" "ec2_endpoint_all_outbound" {
  security_group_id = aws_security_group.ec2_endpoint.id

  description = "Allow all outbound traffic from EC2 interface endpoint"
  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}