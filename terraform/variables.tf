variable "region" {
  description = "AWS region for this project."
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Project name used for resource naming and tagging."
  type        = string
  default     = "cloudcampus-secure-access"
}

variable "vpc_cidr" {
  description = "CIDR block for the project VPC."
  type        = string
  default     = "10.30.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.30.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet."
  type        = string
  default     = "10.30.2.0/24"
}

variable "availability_zone" {
  description = "Availability Zone for the public and private subnets."
  type        = string
  default     = "us-east-2a"
}

variable "my_ip" {
  description = "Your public IP address in CIDR format for SSH access to the bastion host. Example: 203.0.113.10/32"
  type        = string
}

variable "key_name" {
  description = "Existing EC2 Key Pair name used for SSH access."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the bastion host and private backend instance."
  type        = string
  default     = "t2.micro"
}