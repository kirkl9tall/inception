#! /bin/bash
MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password.txt)
MYSQL_PASSWORD=$(cat /run/secrets/db_password.txt)
mysqld_safe --skip-networking &

mysql -u  root  << EOF
CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;
CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$MYSQLPASSWORD';
GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$MYSQL_USER'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '$MYSQL_ROOT_PASSWORD';
FLUSH PREVILEGES;
EOF
mysqladmin -u  root -p$MYSQL_ROOT_PASSWORD shutdown

exec mysqld