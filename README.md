📘 Terraform AWS Infrastructure Project

This repository contains Terraform code to provision infrastructure on AWS.

🏗️ What I built

Provider: AWS (already defined in the repo).

Networking:

A VPC with 2 subnets (subnet-a, subnet-b).

An Internet Gateway and a Route Table with associations.

Storage: An S3 bucket.

Security: Security Group rules for SSH (22) and HTTP (80).

Compute:

Two EC2 instances (one in each subnet).

Each EC2 uses a different user data script (userdata.sh and userdata1.sh) to set up a simple web server.

Load Balancing:

An Application Load Balancer (ALB) with a Target Group that distributes traffic between the two EC2 instances.

When the ALB DNS name is opened in a browser and refreshed, it alternates between the two EC2 web pages (demonstrating load balancing).

⚡ How it works

Terraform provisions the resources with terraform apply.

The ALB forwards requests to the EC2 instances.

Each EC2 serves a different page (userdata.sh vs userdata1.sh).

Refreshing the ALB DNS name shows the load balancer routing traffic to different instances.

🛠️ Files

main.tf → Main Terraform configuration (VPC, Subnets, IGW, Route Table, S3, EC2, ALB).

provider.tf → AWS provider configuration.

variable.tf → Variable definitions.

userdata.sh → EC2 user data for subnet-a instance.

userdata1.sh → EC2 user data for subnet-b instance.

🚀 How to run
