#!/bin/bash
set -Eeuo pipefail

exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting Project 17 WordPress configuration..."

# Non-secret database and EFS values supplied by Terraform.
DB_HOST="${db_host}"
DB_NAME="${db_name}"
DB_SECRET_ARN="${db_secret_arn}"
EFS_ID="${efs_id}"
EFS_ACCESS_POINT="${efs_access_point}"
AWS_REGION="${aws_region}"

# Install Apache, PHP, database and EFS utilities
apt-get update

DEBIAN_FRONTEND=noninteractive apt-get install -y \
    apache2 \
    libapache2-mod-php \
    php \
    php-mysql \
    php-curl \
    php-gd \
    php-mbstring \
    php-xml \
    php-zip \
    php-intl \
    mysql-client \
    nfs-common \
    curl \
    wget \
    unzip \
    openssl \
    jq

# Install AWS CLI v2 from AWS's official Linux distribution.
curl -fsSL \
    "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
    -o "/tmp/awscliv2.zip"
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install
rm -rf /tmp/aws /tmp/awscliv2.zip
aws --version

# Retrieve database credentials securely from AWS Secrets Manager.
DB_SECRET_JSON="$(aws secretsmanager get-secret-value \
    --secret-id "$DB_SECRET_ARN" \
    --region "$AWS_REGION" \
    --query SecretString \
    --output text)"

DB_USER="$(jq -er '.username' <<< "$DB_SECRET_JSON")"
DB_PASSWORD="$(jq -er '.password' <<< "$DB_SECRET_JSON")"

if [[ -z "$DB_USER" || -z "$DB_PASSWORD" ]]; then
    echo "ERROR: Database credentials were not retrieved successfully."
    exit 1
fi

unset DB_SECRET_JSON
export DB_HOST DB_NAME DB_USER DB_PASSWORD

# Install and enable Apache SSL support
a2enmod ssl rewrite headers

# Create a self-signed certificate for HTTPS traffic
install -d -m 0755 /etc/apache2/ssl

openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/apache2/ssl/project17.key \
    -out /etc/apache2/ssl/project17.crt \
    -subj "/CN=project17-wordpress"

chmod 600 /etc/apache2/ssl/project17.key
chmod 644 /etc/apache2/ssl/project17.crt

# Install the Amazon EFS mount helper
curl -fsSL https://amazon-efs-utils.aws.com/efs-utils-installer.sh \
    -o /tmp/efs-utils-installer.sh

bash /tmp/efs-utils-installer.sh --install

# Verify that the EFS mount helper is installed
mount.efs --version

# Configure the WordPress EFS access point
install -d -m 0755 /var/www/html/wp-content

printf '%s\n' \
"${efs_id}:/ /var/www/html/wp-content efs _netdev,tls,accesspoint=${efs_access_point} 0 0" \
>> /etc/fstab

# Mount the WordPress EFS access point
for attempt in $(seq 1 12); do
    if mount /var/www/html/wp-content && mountpoint -q /var/www/html/wp-content; then
        echo "WordPress EFS successfully mounted."
        break
    fi

    echo "WordPress EFS mount attempt $attempt failed; retrying..."
    sleep 10
done

mountpoint -q /var/www/html/wp-content

# Download WordPress
cd /tmp
wget -q https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz

# Remove the default Apache welcome page.
rm -f /var/www/html/index.html

# Install WordPress application files.
cp -a --no-preserve=ownership /tmp/wordpress/. /var/www/html/

# Configure WordPress database connection safely.
php <<'PHP'
<?php
$config = "<?php\n";

$config .= "define('DB_NAME', " . var_export(getenv('DB_NAME'), true) . ");\n";
$config .= "define('DB_USER', " . var_export(getenv('DB_USER'), true) . ");\n";
$config .= "define('DB_PASSWORD', " . var_export(getenv('DB_PASSWORD'), true) . ");\n";
$config .= "define('DB_HOST', " . var_export(getenv('DB_HOST'), true) . ");\n";

$config .= "define('DB_CHARSET', 'utf8mb4');\n";
$config .= "define('DB_COLLATE', '');\n";
$config .= "\$table_prefix = 'wp_';\n";
$config .= "define('WP_DEBUG', false);\n";
$config .= "if (!defined('ABSPATH')) {\n";
$config .= "    define('ABSPATH', __DIR__ . '/');\n";
$config .= "}\n";
$config .= "require_once ABSPATH . 'wp-settings.php';\n";

file_put_contents('/var/www/html/wp-config.php', $config, LOCK_EX);
PHP

# Create the HTTPS health-check endpoint
cat > /var/www/html/healthstatus <<'HEALTH'
healthy
HEALTH

# Configure Apache HTTPS virtual host
cat > /etc/apache2/sites-available/project17.conf <<'APACHE'
<VirtualHost *:443>
    DocumentRoot /var/www/html

    SSLEngine on
    SSLCertificateFile /etc/apache2/ssl/project17.crt
    SSLCertificateKeyFile /etc/apache2/ssl/project17.key

    <Directory /var/www/html>
        AllowOverride All
        Require all granted
    </Directory>

    Alias /healthstatus /var/www/html/healthstatus

    ErrorLog $${APACHE_LOG_DIR}/project17-error.log
    CustomLog $${APACHE_LOG_DIR}/project17-access.log combined
</VirtualHost>
APACHE

a2dissite 000-default.conf
a2ensite project17.conf

# Set ownership and permissions on local WordPress files.
# Do not recursively modify the EFS-mounted wp-content directory.
find /var/www/html -path /var/www/html/wp-content -prune -o \
    -exec chown www-data:www-data {} +

find /var/www/html -path /var/www/html/wp-content -prune -o \
    -type d -exec chmod 755 {} +

find /var/www/html -path /var/www/html/wp-content -prune -o \
    -type f -exec chmod 644 {} +

# Enable and restart Apache
systemctl enable apache2
apache2ctl configtest
systemctl restart apache2

echo "Project 17 WordPress configuration completed."
