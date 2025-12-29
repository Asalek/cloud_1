#!/bin/bash
export name=$(ls /etc/php/)

cd /var/www/html

# Configure PHP-FPM to listen on port 9000 (always do this)
sed -i "s/listen = \/run\/php\/php$name-fpm.sock/listen = 9000/1" /etc/php/$name/fpm/pool.d/www.conf

# Create required directories
mkdir -p /run/php

# Get the public IP of the server
SERVER_IP=$(curl -s ifconfig.me || curl -s icanhazip.com || echo "localhost")
echo "Server IP: $SERVER_IP"

# Wait for MariaDB to be ready and accepting connections with our user
echo "Waiting for MariaDB to be ready..."
until mysql -h mariadb -u "$db_user" -p"$db_passwd" -e "SELECT 1" &>/dev/null; do
    echo "Waiting for database connection..."
    sleep 3
done
echo "MariaDB is ready!"

if [ -f './wp-config-sample.php' ]; then

    mv wp-config-sample.php wp-config.php > /dev/null

    chmod 777 wp-config.php

    sed -i "s/database_name_here/$db_name/1" wp-config.php
    sed -i "s/password_here/$db_passwd/1" wp-config.php
    sed -i "s/username_here/$db_user/1" wp-config.php
    sed -i "s/localhost/mariadb/1" wp-config.php

    wp core install --path=/var/www/html \
                    --title="$wp_title" \
                    --admin_user="$wp_admin" \
                    --admin_password="$wp_admin_psswd" \
                    --admin_email="$wp_admin_email" \
                    --url="https://$SERVER_IP" \
                    --allow-root

    wp user create "$wp_user" "$wp_email" --role=author --user_pass="$wp_psswd" --allow-root

    wp plugin update --all --allow-root --path=/var/www/html
    wp theme install twentysixteen --activate --allow-root --path=/var/www/html
fi

echo "Starting PHP-FPM..."
exec php-fpm$name -F
