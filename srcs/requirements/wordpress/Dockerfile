FROM debian:bullseye

RUN apt update && apt install -y \
    php \
    php-fpm \
    php-mysql \
    wget \
    tar
    
# Download WordPress
RUN mkdir -p /run/php

# Create web root
RUN mkdir -p /var/www/html

# Download WordPress
RUN wget https://wordpress.org/latest.tar.gz && \
    tar -xvf latest.tar.gz && \
    mv wordpress /var/www/html && \
    rm latest.tar.gz

CMD ["php-fpm7.4", "-F"]