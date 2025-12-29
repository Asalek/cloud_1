#!/bin/bash

# Create the socket directory
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

# Initialize database if not exists
if [ ! -d "/var/lib/mysql/mysql" ]; then
    mysql_install_db --user=mysql --datadir=/var/lib/mysql
fi

# Start MariaDB in background to run setup commands
mysqld --user=mysql --datadir=/var/lib/mysql &
pid=$!

# Wait for MariaDB to be ready
sleep 5

# Always ensure database and user exist
mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS $db_name;
CREATE USER IF NOT EXISTS '$db_user'@'%' IDENTIFIED BY '$db_passwd';
GRANT ALL PRIVILEGES ON $db_name.* TO '$db_user'@'%';
FLUSH PRIVILEGES;
EOF

# Stop the background process
kill $pid
wait $pid 2>/dev/null

# Start MariaDB in foreground
exec mysqld --user=mysql --datadir=/var/lib/mysql
