#!/bin/bash
# Update packages
sudo apt-get update -y

# Install Apache
sudo apt-get install -y apache2

# Enable & Start Apache
sudo systemctl enable apache2
sudo systemctl start apache2

# Create custom index.html
echo "<h1>Welcome to Instance 2 - Served by userdata1.sh</h1>" | sudo tee /var/www/html/index.html
