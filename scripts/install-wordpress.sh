
#!/bin/bash
set -euo pipefail

# Update Ubuntu packages
sudo apt-get update

# Install Apache, PHP and EFS mounting tools
sudo apt-get install -y \
  apache2 \
    php \
  php-mysql \
  default-mysql-client \
  cron \
  php-curl \
  php-gd \
  php-mbstring \
  php-xml \
  php-zip \
  php-intl \
  nfs-common \
  curl \
  unzip \
  tar
# Install AWS CLI v2
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
sudo /tmp/aws/install
rm -rf /tmp/aws /tmp/awscliv2.zip

# Verify AWS CLI installation
aws --version
# Install Amazon CloudWatch Agent
wget -q https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb \
  -O /tmp/amazon-cloudwatch-agent.deb

sudo dpkg -i -E /tmp/amazon-cloudwatch-agent.deb
rm -f /tmp/amazon-cloudwatch-agent.deb

# Verify CloudWatch Agent installation
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status || true
# Install Amazon EFS mount helper
curl -fsSL https://amazon-efs-utils.aws.com/efs-utils-installer.sh | sudo sh -s -- --install

# Verify EFS mount helper
mount.efs --version

# Download WordPress
curl -fsSL https://wordpress.org/latest.tar.gz -o /tmp/wordpress.tar.gz

# Install WordPress files
sudo mkdir -p /var/www/html
sudo tar -xzf /tmp/wordpress.tar.gz -C /tmp
sudo cp -a /tmp/wordpress/. /var/www/html/
sudo rm -f /var/www/html/index.html

# Configure Apache
sudo a2enmod rewrite
sudo chown -R www-data:www-data /var/www/html

# Enable Apache at startup
sudo systemctl enable apache2

# Clean up
sudo rm -rf /tmp/wordpress /tmp/wordpress.tar.gz
sudo apt-get clean

echo "WordPress AMI preparation completed."
