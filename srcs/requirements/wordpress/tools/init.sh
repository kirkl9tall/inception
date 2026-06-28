#! /bin/bash
WP_ADMIN_PASSWORD=$(cat /run/secrets/credentials)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

#wait for mariadb to finish creation of the user ect 
while ! mysqladmin ping -h mariadb -u $MYSQL_USER -p$MYSQL_PASSWORD --silent; do
    sleep 1
done

if [ ! -f /var/www/html/wordpress/wp-config.php ]; then
    # create  a directory where  nginx will access to look  for files ect 
mkdir -p /var/www/html/wordpress

wp core download \
    --path=/var/www/html/wordpress \
    --allow-root
    # create a wp-config.php  that configurate the wordpress  to use the database also which user it's going to use
wp config create \
    --path=/var/www/html/wordpress \
    --dbname=$MYSQL_DATABASE \
    --dbuser=$MYSQL_USER \
    --dbpass=$MYSQL_PASSWORD \
    --dbhost=mariadb \
    --allow-root
    #installing worpress  
wp core install \
    --path=/var/www/html/wordpress \
    --url=$DOMAIN_NAME \
    --title="Inception" \
    --admin_user=$WP_ADMIN_USER \
    --admin_password=$WP_ADMIN_PASSWORD \
    --admin_email=$WP_ADMIN_EMAIL \
    --allow-root
wp user create \
    --path=/var/www/html/wordpress \
    $WP_USER $WP_USER_EMAIL \
    --user_pass=$WP_USER_PASSWORD \
    --role=author \
    --allow-root
 # Redis cache setup
    wp plugin install redis-cache --activate \
        --path=/var/www/html/wordpress \
        --allow-root

    wp config set WP_REDIS_HOST redis \
        --path=/var/www/html/wordpress \
        --allow-root

    wp redis enable \
        --path=/var/www/html/wordpress \
        --allow-root
fi
mkdir -p /run/php
exec php-fpm7.4 -F