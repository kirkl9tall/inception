FROM debian:bullseye

RUN  apt-get update && apt-get install -y nginx \
    openssl\
    gettext-base

COPY tools/init.sh /init.sh
COPY conf/nginx.conf /etc/nginx/conf.d/nginx.conf

RUN chmod +x /init.sh

EXPOSE 443

ENTRYPOINT ["sh","/init.sh"]