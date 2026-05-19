#!/bin/bash

cat <<'EOF' > /home/ec2-user/cloudcampus-project-info.txt
CloudCampus Secure Access

Project purpose:
This EC2 instance is part of a private subnet and VPC endpoints lab.

Key architecture goals:
- Bastion host is placed in the public subnet.
- Backend EC2 instance is placed in the private subnet.
- Private EC2 has no public IP.
- Private EC2 has no NAT Gateway route.
- Private EC2 accesses Amazon S3 through an S3 Gateway Endpoint.
- Private EC2 accesses the EC2 API through an EC2 Interface Endpoint with Private DNS enabled.

No real student data is used in this project.
Sample files only.
EOF

cat <<'EOF' > /home/ec2-user/private-ec2-test-commands.txt
CloudCampus Secure Access - Validation Commands

1. Confirm this instance identity:
   hostname
   curl -s http://169.254.169.254/latest/meta-data/instance-id

2. Test internet access. This should fail on the private EC2:
   curl -I https://www.amazon.com --connect-timeout 5

3. Test S3 access through the S3 Gateway Endpoint:
   aws s3 ls

4. Upload a sample file to the project S3 bucket:
   echo "test file from private subnet" > test-from-private-ec2.txt
   aws s3 cp test-from-private-ec2.txt s3://BUCKET_NAME/private-ec2-test.txt

5. Test EC2 API access through the EC2 Interface Endpoint:
   aws ec2 describe-instances --region us-east-2 --output table

6. Test Private DNS resolution for EC2 API:
   getent hosts ec2.us-east-2.amazonaws.com
EOF

chown ec2-user:ec2-user /home/ec2-user/cloudcampus-project-info.txt
chown ec2-user:ec2-user /home/ec2-user/private-ec2-test-commands.txt

chmod 644 /home/ec2-user/cloudcampus-project-info.txt
chmod 644 /home/ec2-user/private-ec2-test-commands.txt