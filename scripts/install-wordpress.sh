#!/bin/bash
set -e

# Update Ubuntu packages
apt-get update

# Install Apache, PHP and EFS mounting tools
apt-get install -y \
  apache2 \
  awscli \
  php \
  php-mysql \
  php-curl \
  php-gd \
  php-mbstring \
  php-xml \
  php-zip \
  php-intl \
  nfs-common \
  curl \
  tar
# Install Amazon EFS mount helper
curl -fsSL https://amazon-efs-utils.aws.com/efs-utils-installer.sh | sudo sh -s -- --install

# Verify EFS mount helper
mount.efs --version

# Download WordPress
curl -fsSL https://wordpress.org/latest.tar.gz -o /tmp/wordpress.tar.gz

# Install WordPress files
mkdir -p /var/www/html
tar -xzf /tmp/wordpress.tar.gz -C /tmp
cp -a /tmp/wordpress/. /var/www/html/
rm -f /var/www/html/index.html

# Configure Apache
a2enmod rewrite
chown -R www-data:www-data /var/www/html

# Enable Apache at startup
systemctl enable apache2

# Clean up
rm -rf /tmp/wordpress /tmp/wordpress.tar.gz
apt-get clean

echo "WordPress AMI preparation completed."
