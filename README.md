# Highly Available WordPress on AWS

A Cloud and DevOps portfolio project demonstrating how to containerise WordPress, configure a reverse proxy, manage infrastructure as code, and design an AWS architecture for high availability.

## Project Overview

This project combines a local Docker-based WordPress environment with Terraform configuration for a proposed AWS deployment architecture.

The local application uses:
- **WordPress** – content management application.
- **MariaDB** – relational database.
- **Nginx** – reverse proxy.
- **Docker Compose** – container orchestration for local development.
- **Terraform** – Infrastructure as Code for AWS resources.

## Homepage Screenshot

![WordPress homepage](docs/homepage.png)

## Architecture

The project is designed around an AWS architecture using:
- Amazon VPC
- Public and private subnets across Availability Zones
- Application Load Balancer
- Security groups
- Private application and database tiers

See the `terraform/` directory for the infrastructure configuration.

## Project Structure

```text
highly-available-wordpress/
├── .github/
├── docker/
│   ├── nginx/
│   └── wordpress/
├── docs/
│   └── homepage.png
├── monitoring/
├── scripts/
├── terraform/
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Run Locally

### Prerequisites
- Docker Engine
- Docker Compose v2
- Git

### Start the application

1. Clone the repository:

   ```bash
   git clone https://github.com/Azingehlucia/highly-available-wordpress-aws.git
   cd highly-available-wordpress-aws
   ```

2. Create a `.env` file containing the required database environment variables:

   ```text
   DB_NAME=wordpress
   DB_USER=wordpressuser
   DB_PASSWORD=replace_with_a_secure_password
   DB_ROOT_PASSWORD=replace_with_a_secure_root_password
   ```

3. Start the containers:

   ```bash
   docker compose up -d
   ```

4. Open WordPress in your browser:

   http://localhost:8080

### Stop the application

```bash
docker compose down
```

## Important Project Scope

The WordPress application currently runs locally using Docker Compose. The AWS infrastructure is represented by Terraform configuration and is not currently a fully deployed, production-ready high-availability WordPress environment.

No custom domain or Route 53 configuration is required for the local demonstration.

## Skills Demonstrated

- AWS infrastructure concepts
- Terraform / Infrastructure as Code
- Docker and Docker Compose
- Linux administration
- Nginx reverse proxy configuration
- WordPress deployment
- MariaDB database integration
- Git and GitHub version control
- Technical documentation
