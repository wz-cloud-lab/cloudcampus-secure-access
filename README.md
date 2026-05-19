# CloudCampus Secure Access

## Private Subnet + Bastion Host + VPC Endpoints on AWS

CloudCampus Secure Access is a hands-on AWS networking project that demonstrates how a backend server in a private subnet can remain isolated from the public internet while still accessing selected AWS services through VPC Endpoints.

This project simulates a secure backend environment for an international education organization. The private backend server represents an internal system that may process sample admissions-related files or infrastructure metadata. No real student data is used in this project.

---

## Project Scenario

An international education organization needs to run backend workloads in AWS. For security and compliance reasons, the backend EC2 instance must not have public internet access.

However, the backend server still needs to access selected AWS services:

- Amazon S3 for sample document storage
- Amazon EC2 API for infrastructure metadata queries

To meet this requirement, the architecture uses:

- A bastion host in a public subnet for controlled SSH access
- A backend EC2 instance in a private subnet
- An S3 Gateway Endpoint for private S3 access
- An EC2 Interface Endpoint with Private DNS for private EC2 API access
- IAM Role-based permissions instead of long-term access keys
- Terraform for infrastructure provisioning

---

## Architecture Overview

```text
Internet
   |
Internet Gateway
   |
Public Subnet
   |
Bastion Host
   |
SSH
   |
Private Subnet
   |
Private EC2 Backend Server
   |
   |--- S3 Gateway Endpoint
   |
   |--- EC2 Interface Endpoint with Private DNS
```

---

## AWS Services Used

- Amazon VPC
- Public Subnet
- Private Subnet
- Internet Gateway
- Route Tables
- Security Groups
- Bastion Host
- Private EC2 Instance
- IAM Role and Instance Profile
- Amazon S3
- S3 Gateway Endpoint
- EC2 Interface Endpoint
- Terraform

---

## Network Design

| Component | CIDR / Setting |
|---|---|
| VPC | 10.30.0.0/16 |
| Public Subnet | 10.30.1.0/24 |
| Private Subnet | 10.30.2.0/24 |
| Region | us-east-2 |
| Availability Zone | us-east-2a |

The bastion host is deployed in the public subnet and has a public IP address.

The backend EC2 instance is deployed in the private subnet and does not have a public IP address.

---

## Route Table Design

### Public Route Table

The public subnet route table includes a default route to the Internet Gateway:

```text
0.0.0.0/0 -> Internet Gateway
```

This allows SSH access to the bastion host from a trusted IP address.

### Private Route Table

The private subnet route table does not include a default route to an Internet Gateway or NAT Gateway.

This means the private EC2 instance cannot directly access the public internet.

The private route table is associated with an S3 Gateway Endpoint, which adds a route to Amazon S3 through an AWS-managed S3 prefix list.

---

## Security Group Design

### Bastion Host Security Group

- Allows SSH from a trusted public IP only
- Allows outbound traffic

### Private EC2 Security Group

- Allows SSH only from the bastion host security group
- Does not allow direct inbound traffic from the internet

### EC2 Interface Endpoint Security Group

- Allows HTTPS traffic from the private EC2 security group
- Used by the private EC2 instance to call the EC2 API privately

---

## IAM Design

The private EC2 instance uses an IAM Role instead of long-term access keys.

The role allows limited access to:

- List the project S3 bucket
- Read and upload sample objects to the project S3 bucket
- Perform read-only EC2 API validation commands

No AWS access keys are stored on the instance.

---

## VPC Endpoint Design

### S3 Gateway Endpoint

The S3 Gateway Endpoint allows the private EC2 instance to access Amazon S3 without using an Internet Gateway or NAT Gateway.

The access path is:

```text
Private EC2
-> Private Route Table
-> S3 Gateway Endpoint
-> Amazon S3
```

### EC2 Interface Endpoint

The EC2 Interface Endpoint allows the private EC2 instance to call the EC2 API privately.

With Private DNS enabled, the standard EC2 API hostname resolves to the private IP address of the VPC endpoint.

The access path is:

```text
Private EC2
-> ec2.us-east-2.amazonaws.com
-> Private DNS resolves to endpoint private IP
-> EC2 Interface Endpoint
-> EC2 API
```

---

## Validation Results

### 1. VPC and Subnet Overview

The project VPC includes one public subnet and one private subnet.

![VPC overview](screenshots/01-vpc-overview.png)

### 2. Public and Private Subnets

The public subnet is used for the bastion host, while the private subnet is used for the backend EC2 instance.

![Public and private subnets](screenshots/02-public-private-subnets.png)

### 3. Route Tables

The public route table has a route to the Internet Gateway. The private route table does not have a default route to the internet.

![Route tables](screenshots/03-route-tables-public-private.png)

### 4. S3 Gateway Endpoint Route Table Association

The S3 Gateway Endpoint is associated with the private route table, allowing private S3 access without a NAT Gateway or Internet Gateway.

![S3 Gateway Endpoint route table](screenshots/04-s3-gateway-endpoint-route-table.png)

### 5. Bastion Host Security Group

The bastion host security group allows SSH access only from a trusted public IP address.

![Bastion security group](screenshots/05-bastion-security-group.png)

### 6. Private EC2 Security Group

The private EC2 security group allows SSH access only from the bastion host security group.

![Private EC2 security group](screenshots/06-private-ec2-security-group.png)

### 7. EC2 Interface Endpoint Security Group

The EC2 Interface Endpoint security group allows HTTPS traffic from the private EC2 security group.

![EC2 endpoint security group](screenshots/07-ec2-endpoint-security-group.png)

### 8. S3 Gateway Endpoint

The S3 Gateway Endpoint provides private connectivity from the private subnet to Amazon S3.

![S3 Gateway Endpoint](screenshots/08-s3-gateway-endpoint.png)

### 9. EC2 Interface Endpoint with Private DNS

The EC2 Interface Endpoint is deployed in the private subnet with Private DNS enabled.

![EC2 Interface Endpoint Private DNS](screenshots/09-ec2-interface-endpoint-private-dns.png)

### 10. Bastion Host and Private EC2

The bastion host has public access for controlled SSH entry. The backend EC2 instance has no public IP address.

![Bastion and Private EC2](screenshots/10-bastion-and-private-ec2.png)

### 11. Private EC2 Has No Internet Access

The private EC2 instance fails to access a public website, confirming that it has no direct internet access.

![Private EC2 no internet access](screenshots/11-private-ec2-no-internet.png)

### 12. Private EC2 Accesses S3 Through Gateway Endpoint

The private EC2 instance successfully lists and uploads files to the project S3 bucket through the S3 Gateway Endpoint.

![S3 access through Gateway Endpoint](screenshots/12-s3-access-through-gateway-endpoint.png)

### 13. Private EC2 Calls EC2 API Through Interface Endpoint

The private EC2 instance successfully calls the EC2 API.

The DNS lookup for `ec2.us-east-2.amazonaws.com` resolves to a private IP address inside the VPC, confirming that Private DNS is working.

![EC2 API through Interface Endpoint](screenshots/13-ec2-api-through-interface-endpoint.png)

---

## Key Learnings

This project demonstrates several important AWS networking concepts:

- How to design a true private subnet
- Why a private subnet does not need a NAT Gateway for selected AWS service access
- How S3 Gateway Endpoints work through route tables
- How Interface Endpoints use private ENIs and security groups
- How Private DNS allows standard AWS CLI commands to use private endpoints
- How IAM Roles allow EC2 instances to access AWS services without access keys
- How Terraform can provision a secure AWS networking lab

---

## Security Notes

This project uses sample files only. No real student data is stored.

The S3 bucket blocks public access and uses default server-side encryption.

The private EC2 instance has no public IP address and cannot be reached directly from the internet.

Access to the private EC2 instance is only possible through the bastion host.

---

## Cleanup

To avoid unnecessary AWS charges, destroy the Terraform-managed resources when the lab is complete:

```bash
cd terraform
terraform destroy
```

Confirm with:

```text
yes
```