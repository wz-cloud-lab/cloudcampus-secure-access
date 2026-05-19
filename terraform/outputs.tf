# -----------------------------
# Network Outputs
# -----------------------------

output "vpc_id" {
  description = "ID of the project VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = aws_subnet.private.id
}

output "public_route_table_id" {
  description = "ID of the public route table."
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table."
  value       = aws_route_table.private.id
}


# -----------------------------
# EC2 Outputs
# -----------------------------

output "bastion_public_ip" {
  description = "Public IP address of the bastion host."
  value       = aws_instance.bastion.public_ip
}

output "bastion_instance_id" {
  description = "Instance ID of the bastion host."
  value       = aws_instance.bastion.id
}

output "private_ec2_private_ip" {
  description = "Private IP address of the private backend EC2 instance."
  value       = aws_instance.private_ec2.private_ip
}

output "private_ec2_instance_id" {
  description = "Instance ID of the private backend EC2 instance."
  value       = aws_instance.private_ec2.id
}


# -----------------------------
# S3 Outputs
# -----------------------------

output "s3_bucket_name" {
  description = "Name of the project S3 bucket."
  value       = aws_s3_bucket.project.bucket
}


# -----------------------------
# VPC Endpoint Outputs
# -----------------------------

output "s3_gateway_endpoint_id" {
  description = "ID of the S3 Gateway Endpoint."
  value       = aws_vpc_endpoint.s3.id
}

output "ec2_interface_endpoint_id" {
  description = "ID of the EC2 Interface Endpoint."
  value       = aws_vpc_endpoint.ec2.id
}

output "ec2_interface_endpoint_dns_names" {
  description = "DNS names of the EC2 Interface Endpoint."
  value       = [for entry in aws_vpc_endpoint.ec2.dns_entry : entry.dns_name]
}


# -----------------------------
# Helper Output
# -----------------------------

output "ssh_to_bastion_example" {
  description = "Example SSH command to connect to the bastion host."
  value       = "ssh -i YOUR_KEY_FILE.pem ec2-user@${aws_instance.bastion.public_ip}"
}