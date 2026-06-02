FROM debian:bullseye

RUN apt update && apt install -y mariadb-server

RUN mkdir -p /run/mysqld && chown -R mysql:mysql /run/mysqld

COPY init.sh /init.sh
RUN chmod +x /init.sh

CMD ["/init.sh"]