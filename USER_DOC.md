# User Documentation — Inception

## Overview

Inception provides a complete WordPress web hosting stack running in Docker containers. The infrastructure includes a WordPress website, a database, a reverse proxy with HTTPS encryption, and several bonus services for administration and monitoring.

## Services Provided

| Service    | Description                              | Access                          |
|------------|------------------------------------------|---------------------------------|
| WordPress  | Content management system (website)      | https://abismail.42.fr          |
| NGINX      | Reverse proxy with TLS (entrypoint)      | Port 443 (HTTPS only)           |
| MariaDB    | Database storing all WordPress data      | Internal only (port 3306)       |
| Redis      | Cache layer for faster page loads        | Internal only (port 6379)       |
| Adminer    | Web interface to manage the database     | http://abismail.42.fr:8080      |
| FTP        | File transfer to WordPress directory     | Port 21                         |
| Portfolio  | Static HTML/CSS website                  | http://abismail.42.fr:8443      |
| Portainer  | Docker container management dashboard    | https://abismail.42.fr:9443     |

## Starting and Stopping the Project

### Start all services
```bash
make
```

### Stop all services
```bash
make down
```

### Restart everything from scratch
```bash
make re
```

## Accessing the Website

1. Open your browser
2. Navigate to `https://abismail.42.fr`
3. The browser will show a security warning (self-signed certificate) — click **Advanced** then **Accept/Proceed**
4. You should see the WordPress website

### WordPress Admin Panel

1. Go to `https://abismail.42.fr/wp-admin`
2. Log in with:
   - **Username**: the value of `WP_ADMIN_USER` in `srcs/.env`
   - **Password**: the content of `secrets/credentials.txt`

## Accessing Adminer (Database Management)

1. Go to `http://abismail.42.fr:8080`
2. Fill in:
   - **System**: MySQL
   - **Server**: `mariadb`
   - **Username**: the value of `MYSQL_USER` in `srcs/.env`
   - **Password**: the content of `secrets/db_password.txt`
   - **Database**: `wordpress`

## Accessing Portainer (Container Management)

1. Go to `https://abismail.42.fr:9443`
2. On first access, create an admin account
3. Select "Local" environment to see all running containers

## Locating and Managing Credentials

### Non-sensitive configuration
File: `srcs/.env`
Contains: domain name, usernames, database name

### Passwords (secrets)
Location: `secrets/` directory at project root

| File                    | Contains                    |
|-------------------------|-----------------------------|
| `db_password.txt`       | MariaDB user password       |
| `db_root_password.txt`  | MariaDB root password       |
| `credentials.txt`       | WordPress admin password    |
| `wp_user_password.txt`  | WordPress second user password |
| `ftp_password.txt`      | FTP user password           |

To change a password, edit the corresponding file and run `make re` to rebuild.

## Checking That Services Are Running

### Quick check
```bash
docker ps
```
All containers should show `Up` in the STATUS column.

### Check specific service logs
```bash
docker logs mariadb
docker logs wordpress
docker logs nginx
docker logs redis
docker logs adminer
docker logs ftp
docker logs portfolio
docker logs portainer
```

### Verify WordPress is accessible
```bash
curl -k https://abismail.42.fr
```
The `-k` flag accepts the self-signed certificate.

### Verify database connection
```bash
docker exec wordpress mysqladmin ping -h mariadb -u wpuser -p$(cat secrets/db_password.txt)
```
Expected output: `mysqld is alive`
