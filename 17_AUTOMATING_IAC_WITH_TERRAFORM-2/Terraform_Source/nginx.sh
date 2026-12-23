#!/bin/bash

set -Eeuo pipefail

# Log user-data execution
exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting Project 17 Nginx reverse proxy configuration..."

# Update package index and install required packages
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y nginx openssl

# Create directory for the Nginx TLS certificate
install -d -m 0755 /etc/nginx/ssl

# Generate a self-signed certificate for the Nginx instance
openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/nginx.key \
    -out /etc/nginx/ssl/nginx.crt \
    -subj "/CN=project17-nginx"

chmod 600 /etc/nginx/ssl/nginx.key
chmod 644 /etc/nginx/ssl/nginx.crt

# Configure Nginx as the HTTPS reverse proxy
cat > /etc/nginx/sites-available/project17 <<'NGINX'
server {
    listen 443 ssl default_server;
    listen [::]:443 ssl default_server;

    server_name _;

    ssl_certificate     /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;

    # HTTPS health-check endpoint for the external ALB
    location /healthstatus {
        access_log off;
        default_type text/plain;
        return 200 "healthy\n";
    }

    # Forward application traffic to the internal ALB
    location / {
        proxy_pass https://${internal_alb_dns};

        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $http_x_forwarded_proto;

        proxy_ssl_server_name on;
        proxy_ssl_verify off;

        proxy_connect_timeout 30s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }
}
NGINX

# Enable the Project 17 site and disable the default site
rm -f /etc/nginx/sites-enabled/default
ln -sfn /etc/nginx/sites-available/project17 /etc/nginx/sites-enabled/project17

# Validate and start Nginx
nginx -t
systemctl enable nginx
systemctl restart nginx

echo "Project 17 Nginx reverse proxy configuration completed successfully."
