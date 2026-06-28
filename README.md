*This project has been created as part of the 42 curriculum by abismail.*

# Inception

## Description

Inception is a system administration project that sets up a small infrastructure composed of multiple Docker services, all running inside a virtual machine. The project uses Docker Compose to orchestrate containers for a WordPress website backed by MariaDB, served through NGINX with TLS encryption.

The infrastructure includes the following mandatory services:
- **NGINX** — reverse proxy and TLS termination (only entrypoint, port 443)
- **WordPress + php-fpm** — content management system
- **MariaDB** — relational database for WordPress

Bonus services:
- **Redis** — in-memory cache for WordPress
- **Adminer** — web-based database management interface
- **FTP (vsftpd)** — file transfer access to WordPress files
- **Static Website** — a simple HTML/CSS portfolio site
- **Portainer** — Docker container management web UI

Each service runs in its own dedicated container, built from custom Dockerfiles based on Debian Bullseye. No ready-made Docker images are used (except for the base OS).

## Instructions

### Prerequisites

- Docker and Docker Compose installed
- A virtual machine (recommended)
- Git

### Installation

```bash
git clone <repository-url>
cd inception
```

### Configuration

1. Create your secrets files:
```bash
echo "your_db_password" > secrets/db_password.txt
echo "your_root_password" > secrets/db_root_password.txt
echo "your_wp_admin_password" > secrets/credentials.txt
echo "your_wp_user_password" > secrets/wp_user_password.txt
echo "your_ftp_password" > secrets/ftp_password.txt
```

2. Edit `srcs/.env` with your settings:
```
DOMAIN_NAME=<login>.42.fr
LOGIN=<your-system-username>
MYSQL_DATABASE=wordpress
MYSQL_USER=<your-db-user>
WP_ADMIN_USER=<your-wp-admin>
WP_ADMIN_EMAIL=<your-email>
WP_USER=<second-user>
WP_USER_EMAIL=<second-user-email>
FTP_USER=<ftp-username>
```

3. Add your domain to `/etc/hosts`:
```bash
sudo echo "127.0.0.1 <login>.42.fr" >> /etc/hosts
```

### Build and Run

```bash
make        # Build and start all services
make down   # Stop services
make clean  # Stop and remove volumes
make fclean # Full cleanup (images, volumes, cache)
make re     # Full rebuild
```

### Accessing Services

| Service         | URL                                |
|-----------------|------------------------------------|
| WordPress       | https://\<login\>.42.fr            |
| Adminer         | http://\<login\>.42.fr:8080        |
| Static Website  | http://\<login\>.42.fr:8443        |
| Portainer       | https://\<login\>.42.fr:9443       |

## Project Description

### Why Docker?

Docker provides lightweight containerization that isolates each service in its own environment. Unlike traditional setups where all services share one OS, Docker ensures each service has only what it needs, improving security, portability, and reproducibility.

### Virtual Machines vs Docker

| Aspect          | Virtual Machine                  | Docker Container                |
|-----------------|----------------------------------|---------------------------------|
| Isolation       | Full OS per VM                   | Shared kernel, isolated process |
| Size            | Gigabytes                        | Megabytes                       |
| Startup time    | Minutes                          | Seconds                         |
| Resource usage  | Heavy (full OS overhead)         | Lightweight                     |
| Portability     | Limited (hypervisor dependent)   | Runs anywhere Docker is installed |
| Use case        | Full OS isolation needed         | Application isolation           |

### Secrets vs Environment Variables

| Aspect          | Environment Variables (.env)     | Docker Secrets                  |
|-----------------|----------------------------------|---------------------------------|
| Visibility      | Visible via `docker inspect`     | Not visible via inspect         |
| Storage         | On disk in .env file             | Mounted in RAM at /run/secrets/ |
| Security        | Lower (can leak in logs/inspect) | Higher (file-based, ephemeral)  |
| Use case        | Non-sensitive config (usernames, domain) | Passwords, API keys      |

In this project, non-sensitive values (database name, usernames, domain) are stored in `.env`, while passwords are stored as Docker secrets.

### Docker Network vs Host Network

| Aspect          | Docker Bridge Network            | Host Network                    |
|-----------------|----------------------------------|---------------------------------|
| Isolation       | Containers get own IP, isolated  | Shares host network directly    |
| Security        | Containers hidden from outside   | No network isolation            |
| Service discovery | Containers reach each other by name | Uses host ports directly    |
| Port conflicts  | Each container has own port space | Shares host port space          |

This project uses a custom bridge network (`inception`) so containers communicate by service name while remaining isolated from the host network.

### Docker Volumes vs Bind Mounts

| Aspect          | Docker Named Volume              | Bind Mount                      |
|-----------------|----------------------------------|---------------------------------|
| Path control    | Docker manages location          | You specify exact host path     |
| Portability     | Works anywhere                   | Path must exist on host         |
| Performance     | Optimized by Docker              | Depends on host filesystem      |
| Inspection      | Hidden in Docker internals       | Directly browsable on host      |

This project uses bind mounts as required by the subject, mapping data to `/home/<login>/data/`.

## Resources

- [Docker official documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress CLI documentation](https://developer.wordpress.org/cli/commands/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [Redis documentation](https://redis.io/docs/)

### AI Usage

AI (Claude) was used as a learning companion throughout this project for:
- Understanding Docker concepts (images, containers, volumes, networks)
- Debugging configuration issues (Dockerfile syntax, NGINX config, init scripts)
- Explaining Linux system administration concepts (PID 1, permissions, sockets)
- Reviewing and correcting configuration files

All code was written and understood by the student. AI was not used to generate complete solutions but rather to explain concepts and guide the learning process.
