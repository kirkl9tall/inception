# Developer Documentation — Inception

## Setting Up the Environment from Scratch

### Prerequisites

- Linux-based OS (or VM running Linux)
- Docker Engine installed
- Docker Compose plugin installed
- Git
- Make

### 1. Clone the Repository

```bash
git clone <repository-url>
cd inception
```

### 2. Create the Secrets Files

```bash
mkdir -p secrets
echo "your_db_password" > secrets/db_password.txt
echo "your_root_password" > secrets/db_root_password.txt
echo "your_wp_admin_password" > secrets/credentials.txt
echo "your_wp_user_password" > secrets/wp_user_password.txt
echo "your_ftp_password" > secrets/ftp_password.txt
```

These files must never be committed to Git. They are listed in `.gitignore`.

### 3. Configure Environment Variables

Edit `srcs/.env`:

```dotenv
DOMAIN_NAME=<login>.42.fr
LOGIN=<your-system-username>
MYSQL_DATABASE=wordpress
MYSQL_USER=<choose-a-db-user>
WP_ADMIN_USER=<choose-admin-name>
WP_ADMIN_EMAIL=<your-email>
WP_USER=<second-username>
WP_USER_EMAIL=<second-user-email>
FTP_USER=<ftp-username>
```

Important: no spaces around `=` signs.

### 4. Configure DNS

Add your domain to the hosts file:

```bash
sudo sh -c 'echo "127.0.0.1 <login>.42.fr" >> /etc/hosts'
```

## Building and Launching the Project

### Using the Makefile

```bash
make        # Create data directories, build images, start all containers
make down   # Stop all containers
make clean  # Stop containers and remove volumes
make fclean # Full cleanup: containers, images, volumes, cache
make re     # Full rebuild from scratch
```

### Manual Docker Compose Commands

```bash
# Build and start
docker compose -f srcs/docker-compose.yml up --build -d

# Stop
docker compose -f srcs/docker-compose.yml down

# Stop and remove volumes
docker compose -f srcs/docker-compose.yml down -v

# View logs
docker compose -f srcs/docker-compose.yml logs -f
```

## Managing Containers and Volumes

### Container Management

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# View logs of a specific service
docker logs <container_name>

# Follow logs in real-time
docker logs -f <container_name>

# Execute a command inside a container
docker exec -it <container_name> /bin/bash

# Restart a single container
docker restart <container_name>
```

### Volume Management

```bash
# List all volumes
docker volume ls

# Inspect a volume
docker volume inspect <volume_name>

# Remove unused volumes
docker volume prune
```

### Network Management

```bash
# List networks
docker network ls

# Inspect the inception network
docker network inspect srcs_inception
```

## Project Structure

```
inception/
├── Makefile                          # Build automation
├── secrets/                          # Passwords (never committed)
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── credentials.txt
│   ├── wp_user_password.txt
│   └── ftp_password.txt
└── srcs/
    ├── .env                          # Environment variables
    ├── docker-compose.yml            # Service orchestration
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/my.cnf           # MariaDB configuration
        │   └── tools/init.sh         # DB initialization script
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/www.conf         # php-fpm configuration
        │   └── tools/init.sh         # WordPress setup script
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/nginx.conf       # NGINX configuration
        │   └── tools/init.sh         # TLS certificate generation
        └── bonus/
            ├── redis/
            ├── adminer/
            ├── ftp/
            ├── website/
            └── portainer/
```

## Data Storage and Persistence

### Where Data Lives

| Data               | Container Path                  | Host Path                              |
|--------------------|---------------------------------|----------------------------------------|
| MariaDB database   | /var/lib/mysql                  | /home/\<login\>/data/mariadb           |
| WordPress files    | /var/www/html/wordpress         | /home/\<login\>/data/wordpress         |

These are bind mounts defined in `docker-compose.yml`. Data in these directories persists across container restarts and rebuilds.

### What Happens When...

| Action                              | Data Impact                                    |
|-------------------------------------|------------------------------------------------|
| `docker compose down`               | Data preserved (containers removed)            |
| `docker compose down -v`            | Volumes removed — data lost                    |
| `make clean`                        | Volumes removed — data lost                    |
| `make down`                         | Data preserved                                 |
| Delete host data directory          | Fresh install on next startup                  |
| Container crash + restart           | Data preserved (bind mount survives)           |

### Secrets Flow

Secrets are stored as plain text files in `secrets/` on the host. Docker Compose reads them and mounts them inside containers at `/run/secrets/<name>` (without the .txt extension). Init scripts read them using `cat`:

```bash
DB_PASSWORD=$(cat /run/secrets/db_password)
```

Environment variables from `.env` are injected into containers by Docker Compose via the `env_file` directive. They are accessed in scripts as `$VARIABLE_NAME`.
