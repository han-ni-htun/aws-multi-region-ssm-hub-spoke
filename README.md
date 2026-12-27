# Multi-Region AWS SSM Hub-and-Spoke Architecture

## Overview

This project demonstrates a secure, multi-region AWS infrastructure using Terraform, centralized VPC interface endpoints, and AWS Systems Manager Session Manager.

Private EC2 instances across Singapore, Tokyo, and Ireland can be managed without public IP addresses, SSH access, bastion hosts, or NAT Gateways.

The infrastructure uses a reusable Terraform module to ensure consistent deployment across all three AWS regions.

## Architecture

![Architecture](docs/architecture.png)

[Open Architecture in Excalidraw](https://excalidraw.com/#url=https%3A%2F%2Fraw.githubusercontent.com%2Fhan-ni-htun%2Faws-multi-region-ssm-hub-spoke%2Fmain%2Fdocs%2Farchitecture.excalidraw)

[Excalidraw Source File](docs/architecture.excalidraw)

### AWS Regions

| Region | Region Code |
|---|---|
| Singapore | ap-southeast-1 |
| Tokyo | ap-northeast-1 |
| Ireland | eu-west-1 |

### Infrastructure Components

| Resource | Quantity |
|---|---:|
| AWS Regions | 3 |
| Hub VPCs | 3 |
| Spoke VPCs | 6 |
| Private Subnets | 9 |
| Private EC2 Instances | 6 |
| VPC Peering Connections | 6 |
| Interface VPC Endpoints | 12 |
| Route 53 Private Hosted Zones | 12 |
| Route 53 Alias Records | 15 |
| Private S3 Buckets | 3 |
| IAM Roles | 3 |
| Terraform-managed Resources | 144 |

## Network Design

All VPC CIDR blocks are non-overlapping.

| Region | Hub VPC | Spoke VPC-1 | Spoke VPC-2 |
|---|---|---|---|
| Singapore | 10.10.0.0/16 | 10.11.0.0/16 | 10.12.0.0/16 |
| Tokyo | 10.20.0.0/16 | 10.21.0.0/16 | 10.22.0.0/16 |
| Ireland | 10.30.0.0/16 | 10.31.0.0/16 | 10.32.0.0/16 |

Each VPC contains one private /24 subnet.

Each Spoke VPC is connected to its regional Hub VPC through VPC peering.

There are no direct Spoke-to-Spoke or cross-region peering connections.

## Centralized VPC Interface Endpoints

Each Hub VPC contains four interface endpoints:

| Endpoint | Purpose |
|---|---|
| ssm | Systems Manager API communication |
| ssmmessages | Session Manager communication and data channels |
| ec2messages | Legacy SSM Agent messaging compatibility |
| s3 | Private S3 object and SSM Agent package downloads |

The Spoke VPCs share these centralized endpoints through VPC peering.

## Private DNS Resolution

Automatic private DNS is disabled on the interface endpoints.

Custom Route 53 private hosted zones are created and associated with the Hub VPC and both Spoke VPCs in each region.

A Alias records resolve standard regional AWS service hostnames to the private interface endpoints.

An additional wildcard Alias record supports regional S3 bucket hostnames.

This allows private EC2 instances to communicate with AWS services using their standard DNS names without requiring internet connectivity.

## Security Design

- Private EC2 instances without public IP addresses
- No inbound SSH access
- No bastion hosts
- No Internet Gateways or NAT Gateways
- HTTPS connectivity through VPC interface endpoints
- Restricted security group ingress and egress rules
- IMDSv2 enforcement
- Encrypted EBS root volumes
- S3 server-side encryption
- S3 Block Public Access
- IAM instance profiles with restricted permissions
- S3 GetObject permissions restricted to required objects and the designated VPC endpoint using aws:SourceVpce

The AmazonSSMManagedInstanceCore policy enables communication between the SSM Agent and AWS Systems Manager.

## Terraform Design

The infrastructure follows a modular approach.

A single regional child module is reused across all three AWS regions using AWS provider aliases.

Terraform features used:

- Reusable child modules
- Provider aliases
- Input variables and outputs
- for_each resource iteration
- Local values
- cidrsubnet() and cidrhost()
- Data sources
- Explicit resource dependencies
- Provider dependency locking

## Project Structure

```text
aws-multi-region-ssm-hub-spoke/
├── main.tf
├── providers.tf
├── versions.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars.example
├── .terraform.lock.hcl
├── .gitignore
├── README.md
├── modules/
│   └── regional-hub-spoke/
│       ├── versions.tf
│       ├── variables.tf
│       ├── vpc.tf
│       ├── subnets.tf
│       ├── route-tables.tf
│       ├── peering.tf
│       ├── routes.tf
│       ├── security-groups.tf
│       ├── endpoints.tf
│       ├── route53.tf
│       ├── iam.tf
│       ├── ec2.tf
│       ├── s3.tf
│       └── outputs.tf
└── docs/
    ├── architecture.png
    ├── architecture.excalidraw
    └── screenshots/
```

## Deployment

### Prerequisites

- Terraform
- AWS CLI
- AWS Session Manager Plugin
- Valid AWS credentials
- IAM permissions to provision the required infrastructure

### Initialize and Deploy

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Retrieve deployment outputs:

```bash
terraform output
```

## Testing and Validation

### 1. Multi-Region SSM Connectivity

All six private EC2 instances were successfully accessed through AWS Systems Manager Session Manager.

![Multi-region SSM status](docs/screenshots/multi-region-ssm-online.png)

### 2. Private EC2 Access

Session Manager connectivity was established without public IP addresses, SSH keys, or bastion hosts.

![Private EC2 Session](docs/screenshots/tokyo-spoke1-ssm-session.png)

### 3. Private DNS Resolution

The AWS service DNS names resolved to the private IP addresses of the centralized interface endpoints.

![Private DNS Resolution](docs/screenshots/tokyo-private-dns-resolution.png)

Observed endpoint IP addresses:

| Service | Singapore | Tokyo | Ireland |
|---|---|---|---|
| SSM | 10.10.1.166 | 10.20.1.217 | 10.30.1.204 |
| SSM Messages | 10.10.1.222 | 10.20.1.23 | 10.30.1.169 |
| EC2 Messages | 10.10.1.233 | 10.20.1.202 | 10.30.1.8 |
| S3 | 10.10.1.177 | 10.20.1.84 | 10.30.1.187 |

These IP addresses were observed during testing and may change during future deployments.

### 4. Private S3 Connectivity

All six EC2 instances successfully downloaded Han.txt from their regional private S3 bucket using the centralized S3 interface endpoint.

The instances also successfully downloaded the official SSM Agent RPM package from the regional AWS-managed S3 bucket.

![Private S3 Download](docs/screenshots/tokyo-spoke1-s3-download.png)

The SSM Agent package was downloaded for connectivity verification only. It was not installed or updated.

### 5. Network Isolation

The following security checks were performed:

- Verified all nine private route tables.
- Confirmed that no default internet routes were configured.
- Confirmed that no direct Spoke-to-Spoke routes were configured.
- Confirmed that no cross-region routes were configured.
- Confirmed that direct HTTPS requests to a public website timed out from a tested instance in each region.

## Infrastructure Validation

The infrastructure was manually validated across all six
private EC2 instances in three AWS regions.

| Instance | SSM Session | Private DNS | S3 Download | SSM Agent RPM Download |
|---|---|---|---|---|
| Singapore Spoke-1 | PASS | PASS | PASS | PASS |
| Singapore Spoke-2 | PASS | PASS | PASS | PASS |
| Tokyo Spoke-1 | PASS | PASS | PASS | PASS |
| Tokyo Spoke-2 | PASS | PASS | PASS | PASS |
| Ireland Spoke-1 | PASS | PASS | PASS | PASS |
| Ireland Spoke-2 | PASS | PASS | PASS | PASS |

**Result: 24/24 manual connectivity and download tests passed.**

## Resource Cleanup

All AWS resources managed by this Terraform project were destroyed after testing to avoid unnecessary infrastructure costs.

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
terraform state list
```

Final result:

```text
Apply complete! Resources: 0 added, 0 changed, 144 destroyed.
```

The Terraform state was verified to contain no remaining managed resources.

## Production Considerations

This project uses a single Availability Zone per region as a cost-conscious lab environment.

Potential production improvements include:

- Multi-AZ deployment for high availability
- Remote Terraform state management and state locking
- CI/CD pipelines for Terraform validation and deployment
- Centralized monitoring and audit logging
- More granular VPC endpoint policies
- Transit Gateway for larger hub-and-spoke environments

## Key Learning Outcomes

- Multi-region AWS infrastructure deployment
- Hub-and-spoke network design
- Centralized AWS PrivateLink endpoints
- VPC peering and private routing
- Cross-VPC DNS resolution
- Secure EC2 management with AWS Systems Manager
- IAM least-privilege principles
- Reusable Terraform module development
- Infrastructure testing and security verification
- Infrastructure lifecycle management

## Technologies

AWS | Terraform | Amazon VPC | AWS PrivateLink | Route 53 | EC2 | Systems Manager | IAM | Amazon S3 | Linux | Git