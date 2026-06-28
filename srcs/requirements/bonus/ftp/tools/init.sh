#!/bin/bash

FTP_PASSWORD=$(cat /run/secrets/ftp_password)

useradd -m -d /etc/vsftpd $FTP_USER

echo "abismail:$FTP_PASSWORD" | chpasswd

chown -R $FTP_USER:$FTP_USER /var/www/html/wordpress

exec vsftpd /etc/vsftpd.conf