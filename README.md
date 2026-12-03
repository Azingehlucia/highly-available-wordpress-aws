# Highly Available WordPress on AWS

A Cloud and DevOps portfolio project demonstrating Infrastructure as Code, configuration management, containerisation, automation, security and high-availability architecture using AWS, Terraform, Packer and Docker.

## Project Overview

This project demonstrates the design of a highly available WordPress hosting environment on AWS, alongside a locally running Docker-based WordPress application.

The solution is designed to support multiple WordPress application servers, shared file storage, a highly available database tier and load balancing.

**Project status:** Local application implemented. AWS infrastructure configured using Terraform and Packer but intentionally not deployed. This project is maintained with a zero-spend constraint.

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Proposed cloud infrastructure |
| Terraform | Infrastructure as Code |
| Packer | Automated WordPress AMI preparation |
| Docker | Application containerisation |
| Docker Compose | Local application orchestration |
| WordPress | Content management system |
| MariaDB | Local relational database |
| Amazon RDS | Proposed managed database |
| Amazon EFS | Proposed shared WordPress storage |
| Application Load Balancer | Proposed application traffic distribution |
| AWS Systems Manager Parameter Store | Proposed secure parameter storage |
| AWS IAM | Identity and access management |
| Nginx | Reverse proxy |
| Linux / Bash | Administration and automation |
| Git / GitHub | Version control |

## Architecture Design

The proposed AWS architecture includes:

- **Amazon VPC:** Isolated network environment.
- **Public subnets:** Host the Application Load Balancer across two Availability Zones.
- **Private application subnets:** Host WordPress EC2 instances managed by an Auto Scaling Group.
- **Private database subnets:** Host Amazon RDS MySQL configured for Multi-AZ availability.
- **Application Load Balancer:** Distributes incoming HTTP traffic between application instances.
- **Amazon EFS:** Provides shared storage for WordPress uploads.
- **AWS Systems Manager Parameter Store:** Stores database credentials and shared WordPress authentication keys as encrypted parameters.
- **AWS IAM:** Provides EC2 instances with permissions to retrieve required parameters.
- **VPC endpoints:** Support private access to Systems Manager without a NAT gateway.

The design avoids a custom domain and Route 53 dependency.

## Architecture Diagram

The following diagram illustrates the proposed AWS architecture. It represents the intended infrastructure design and has not been deployed or tested in AWS.

```mermaid
flowchart TB
    Internet((Internet)) --> ALB

    subgraph AWS["AWS Cloud"]
        subgraph VPC["Amazon VPC"]
            ALB["Application Load Balancer"]

            subgraph AZA["Availability Zone A"]
                EC2A["WordPress EC2 Instance A"]
                EFSA["EFS Mount Target A"]
            end

            subgraph AZB["Availability Zone B"]
                EC2B["WordPress EC2 Instance B"]
                EFSB["EFS Mount Target B"]
            end

            subgraph Storage["Shared and Database Services"]
                EFS[("Amazon EFS<br/>Shared WordPress Uploads")]
                RDS[("Amazon RDS MySQL<br/>Multi-AZ")]
            end

                                    VPCE["SSM VPC Interface Endpoint"]
        end

        SSM["Systems Manager Parameter Store"]
    end

    ALB --> EC2A
    ALB --> EC2B

    EC2A --> EFSA
    EC2B --> EFSB
    EFSA --> EFS
    EFSB --> EFS

    EC2A --> RDS
    EC2B --> RDS

    EC2A --> VPCE
    EC2B --> VPCE
    VPCE --> SSM

    classDef proposed stroke-dasharray: 5 5
    class ALB,EC2A,EC2B,EFSA,EFSB,EFS,RDS,SSM,VPCE proposed
```

## Local Application

The local environment uses Docker Compose to run:

- WordPress application.
- MariaDB database.
- Nginx reverse proxy.

A WordPress homepage and supporting project pages are included.

### Homepage Screenshot

![WordPress homepage](docs/homepage.png)

## Project Structure

```text
highly-available-wordpress/
├── docs/
│   └── homepage.png
├── packer/
│   └── wordpress.pkr.hcl
├── scripts/
│   ├── install-wordpress.sh
│   └── wordpress-user-data.sh.tftpl
├── terraform/
│   ├── alb.tf
│   ├── ec2.tf
│   ├── efs.tf
│   ├── iam.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── rds.tf
│   ├── secrets.tf
│   ├── security-groups.tf
│   ├── variables.tf
│   ├── vpc.tf
│   └── vpc-endpoints.tf
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Run Locally

### Prerequisites

- Docker Engine
- Docker Compose v2
- Git

### 1. Clone the repository

```bash
git clone https://github.com/Azingehlucia/highly-available-wordpress-aws.git

cd highly-available-wordpress-aws
```

### 2. Configure environment variables

Create a local `.env` file containing:

```env
DB_NAME=wordpress
DB_USER=wordpressuser
DB_PASSWORD=replace_with_a_secure_password
DB_ROOT_PASSWORD=replace_with_a_secure_root_password
```

Use your own secure local passwords. Never commit `.env` to GitHub.

### 3. Start the application

```bash
docker compose up -d
```

### 4. Open WordPress

Visit:

http://localhost:8080

### 5. Stop the application

```bash
docker compose down
```

## Infrastructure Validation

The Terraform configuration has been checked locally using:

```bash
terraform -chdir=terraform fmt

terraform -chdir=terraform validate
```

The Packer configuration has been checked using:

```bash
packer validate packer/wordpress.pkr.hcl
```

The shell scripts have been syntax-checked using:

```bash
bash -n scripts/install-wordpress.sh

bash -n scripts/wordpress-user-data.sh.tftpl
```

These checks do not deploy AWS infrastructure.

## Security Considerations

The project incorporates several security practices:

- Private application and database subnets.
- Security groups restricting traffic between tiers.
- IAM roles and least-privilege parameter access.
- Encrypted Systems Manager SecureString parameters.
- Encrypted EFS storage.
- IMDSv2 required for EC2 instances.
- Sensitive local files excluded through `.gitignore`.
- No hardcoded AWS access keys in application scripts.

Terraform state and variable files are kept out of the public repository because they may contain sensitive information.

## Cost Considerations

This project is maintained under a zero-spend constraint.

The AWS architecture is a design and configuration exercise, not a deployed service. AWS deployment, Packer AMI builds and other potentially billable cloud operations are intentionally excluded.

Local Docker development and configuration validation are used to demonstrate practical skills without provisioning paid AWS infrastructure.

## Skills Demonstrated

- AWS architecture and high availability design.
- Terraform Infrastructure as Code.
- Packer image automation.
- Docker and Docker Compose.
- Linux administration.
- Bash scripting.
- WordPress and MariaDB configuration.
- Nginx reverse proxy.
- AWS IAM and security design.
- Systems Manager Parameter Store.
- Git and GitHub.
- Technical documentation.

## Repository

GitHub: https://github.com/Azingehlucia/highly-available-wordpress-aws

## CI/CD Pipeline

GitHub Actions provides automated validation on pushes to the main branch and pull requests.

The workflow (`.github/workflows/ci.yml`) checks:

- Terraform formatting and configuration validity.
- Packer formatting and configuration validity.
- Bash script syntax.
- CloudWatch Agent JSON configuration.
- Docker Compose configuration.

The pipeline performs validation only. It does not deploy infrastructure or require AWS credentials.

## Backup and Recovery

The project includes an automated WordPress backup script (`scripts/backup.sh`).

The intended AWS backup process:

- Retrieves database credentials securely from Systems Manager Parameter Store.
- Creates a compressed WordPress files archive.
- Creates a compressed MySQL database dump.
- Uploads both archives to a private S3 backup bucket.
- Uses S3 versioning and lifecycle configuration to retain backup versions for 30 days.

The EC2 startup configuration installs the backup script and schedules it to run daily.

**Recovery considerations:**

1. Restore the WordPress files archive to the application filesystem.
2. Restore the database dump into the WordPress database.
3. Reconnect the application to the shared EFS uploads directory.
4. Verify WordPress configuration and application health.

A full AWS restore exercise has not been performed. Recovery time (RTO) and recovery point (RPO) targets remain to be established through testing.

## Monitoring and Logging

The project includes Amazon CloudWatch monitoring configuration.

Configured monitoring includes:

- EC2 CPU utilisation, memory utilisation and disk utilisation metrics.
- Apache access and error log collection.
- WordPress backup log collection.
- EC2 high CPU alarm.
- RDS high CPU alarm.
- Application Load Balancer target 5XX error alarm.
- 30-day retention for the configured CloudWatch log groups.

These are infrastructure configurations and have not been verified against a deployed AWS environment.

## Operational Considerations

Before a real production deployment:

- Configure HTTPS and an SSL certificate.
- Establish a custom domain if required.
- Test database failover and application instance replacement.
- Perform a backup restoration test.
- Verify CloudWatch metrics, logs and alarms.
- Define and test RTO and RPO objectives.
- Review AWS permissions, security groups and estimated running costs.

Route 53 and custom-domain configuration are intentionally deferred because this project currently uses no custom domain.

## Project Limitations

This portfolio project demonstrates local application operation and cloud infrastructure configuration.

The AWS architecture has not been deployed as a complete environment. Consequently, AWS high availability, failover, load handling, backup restoration and monitoring behaviour have not been demonstrated through live cloud testing.

The local WordPress application has been tested through Docker Compose and returned HTTP 200 from the local Nginx endpoint.
