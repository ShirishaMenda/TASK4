Terraform – Private EC2 with Strapi Application
Overview

This project uses Terraform to deploy a secure AWS infrastructure that runs a Strapi application on a private EC2 instance.
The application is exposed through a Load Balancer in a public subnet, while the EC2 instance itself has no public IP.

All environment-specific values (CIDRs, instance size, AMI, tags, etc.) are managed using .tfvars files.

Access to the EC2 instance is performed only via AWS Session Manager, assuming the user already has an IAM role with required permissions.


# Terraform Deployment – Private EC2 with Strapi (Simple Explanation)

This README explains **what was done** using Terraform to deploy a **private EC2 instance running Strapi**, step by step, in a very simple way. No architecture or code details are included.

---

## 1. Network Setup (VPC and Subnets)

* A **custom VPC** was created to isolate all AWS resources.
* Two types of subnets were created:

  * **Public Subnet**: Used for internet-facing resources.
  * **Private Subnet**: Used for the EC2 instance running Strapi.
* The EC2 instance is placed **only in the private subnet**, so it is not directly exposed to the internet.

---

## 2. Internet Access Using NAT Gateway

* An **Internet Gateway** is attached to the VPC.
* A **NAT Gateway** is created in the public subnet.
* The private subnet routes outbound traffic through the NAT Gateway.

This allows:

* EC2 in the private subnet to download packages (Docker, Strapi, etc.)
* No inbound internet access to the EC2 instance

---

## 3. Security Groups (Access Control)

* Security groups are used as virtual firewalls.
* Rules applied:

  * Load Balancer: Allows HTTP access from the internet.
  * EC2 Instance: Allows traffic **only from the Load Balancer**.

This ensures the application is protected and not publicly reachable.

---

## 4. Key Pair for Login

* An EC2 **key pair** is created and attached to the instance.
* This allows secure login if needed.
* However, direct SSH from the internet is not used.

---

## 5. Access Using AWS Session Manager

* The EC2 instance has an **IAM role** attached.
* This role allows access via **AWS Systems Manager Session Manager**.

This means:

* No SSH ports are opened
* No public IP is required
* Secure access using AWS console or CLI

---

## 6. Load Balancer in Public Subnet

* An **Application Load Balancer (ALB)** is deployed in the public subnet.
* The ALB forwards traffic to the EC2 instance in the private subnet.

This allows:

* Public access to the Strapi application
* EC2 remains private and secure

---

## 7. EC2 Instance and User Data

* A private EC2 instance is launched.
* **User data script** runs automatically on startup.

The script:

* Installs Docker
* Starts Docker service
* Pulls and runs the **Strapi application** container

No manual setup is required after launch.

---

## 8. Environment Management Using tfvars

* All environment-specific values are stored in **tfvars files**.
* Examples:

  * Instance size
  * Region
  * CIDR ranges
  * Environment name (dev, stage, prod)

This makes it easy to:

* Reuse the same Terraform code
* Deploy to multiple environments safely

---

## 9. Application Access

* Users access Strapi through the **Load Balancer DNS name**.
* Admin access to the EC2 instance is done via **Session Manager** only.

---

## Summary

* Private EC2 running Strapi
* Secure outbound internet via NAT Gateway
* Public access through Load Balancer
* No SSH or public IPs
* Docker-based app deployment using user data
* Environment differences handled via tfvars