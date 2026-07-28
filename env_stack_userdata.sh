#!/bin/bash

set -e

###########################################
# Consolidated Stack: Tier1 (web) + Tier2 (app) +
# any enabled emerging-tech services, all as Docker
# containers on ONE instance via docker-compose.
# Environment: ${environment}
###########################################

apt-get update -y

apt-get install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable docker
systemctl start docker

usermod -aG docker azureuser

mkdir -p /opt/app

###########################################
# Build docker-compose.yml
# Tier1 (web) -> host port 8080
# Tier2 (app) -> host port 9090
# Emerging-tech services -> their own dedicated ports
###########################################

cat <<EOF > /opt/app/docker-compose.yml
services:

  portainer:
    image: portainer/portainer-ce:latest
    container_name: portainer-${environment}
    restart: unless-stopped
    ports:
      - "9000:9000"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - portainer_data:/data
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  web:
    image: ${web_image}
    container_name: web-tier1-${environment}
    restart: unless-stopped
    ports:
      - "8080:80"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  app:
    image: ${app_image}
    container_name: app-tier2-${environment}
    restart: unless-stopped
    ports:
      - "9090:8080"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  redis:
    image: redis:8
    container_name: redis-${environment}
    restart: unless-stopped
    command: redis-server --appendonly yes
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
%{ if gpu_enabled ~}

  gpu-ai-workload:
    image: ${gpu_image}
    container_name: gpu-ai-workload-${environment}
    restart: unless-stopped
    ports:
      - "${gpu_port}:${gpu_port}"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
%{ endif ~}
%{ if runtime_enabled ~}

  python-runtime:
    image: python:3.12
    container_name: python-runtime-${environment}
    command: sleep infinity
    restart: unless-stopped

  node-runtime:
    image: node:22
    container_name: node-runtime-${environment}
    command: sleep infinity
    restart: unless-stopped

  java-runtime:
    image: eclipse-temurin:21
    container_name: java-runtime-${environment}
    command: sleep infinity
    restart: unless-stopped

  golang-runtime:
    image: golang:1.22
    container_name: go-runtime-${environment}
    command: sleep infinity
    restart: unless-stopped

  jupyter:
    image: jupyter/base-notebook:latest
    container_name: jupyter-notebook-${environment}
    restart: unless-stopped
    environment:
      JUPYTER_TOKEN: ${runtime_jupyter_token}
    ports:
      - "8888:8888"
    volumes:
      - jupyter_data:/home/jovyan/work
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  mysql:
    image: mysql:8.4
    container_name: mysql-db-${environment}
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: ${runtime_mysql_root_password}
      MYSQL_DATABASE: appdb
      MYSQL_USER: appuser
      MYSQL_PASSWORD: ${runtime_mysql_user_password}
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 30s
      timeout: 10s
      retries: 3
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  mariadb:
    image: mariadb:11
    container_name: mariadb-db-${environment}
    restart: unless-stopped
    environment:
      MARIADB_ROOT_PASSWORD: ${runtime_mariadb_root_password}
      MARIADB_DATABASE: appdb
      MARIADB_USER: appuser
      MARIADB_PASSWORD: ${runtime_mariadb_user_password}
    ports:
      - "3307:3306"
    volumes:
      - mariadb_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"]
      interval: 30s
      timeout: 10s
      retries: 3
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  postgres:
    image: postgres:17
    container_name: postgres-db-${environment}
    restart: unless-stopped
    environment:
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: ${runtime_postgres_password}
      POSTGRES_DB: appdb
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U admin"]
      interval: 30s
      timeout: 10s
      retries: 3
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  mongodb:
    image: mongo:8
    container_name: mongodb-${environment}
    restart: unless-stopped
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: ${runtime_mongodb_password}
    ports:
      - "27017:27017"
    volumes:
      - mongodb_data:/data/db
    healthcheck:
      test: ["CMD", "mongosh", "--eval", "db.adminCommand('ping')"]
      interval: 30s
      timeout: 10s
      retries: 3
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  httpd:
    image: httpd:2.4
    container_name: apache-server-${environment}
    restart: unless-stopped
    ports:
      - "8180:80"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  tomcat:
    image: tomcat:11-jdk21
    container_name: tomcat-server-${environment}
    restart: unless-stopped
    ports:
      - "8181:8080"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  wildfly:
    image: quay.io/wildfly/wildfly:latest
    container_name: wildfly-server-${environment}
    restart: unless-stopped
    ports:
      - "8182:8080"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
%{ endif ~}
%{ for svc in enabled_services ~}

  ${svc.name}:
    image: ${svc.image}
    container_name: ${svc.name}-${environment}
    restart: unless-stopped
    ports:
      - "${svc.port}:${svc.port}"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
%{ endfor ~}

volumes:
  portainer_data:
  redis_data:
%{ if runtime_enabled ~}
  jupyter_data:
  mysql_data:
  mariadb_data:
  postgres_data:
  mongodb_data:
%{ endif ~}
EOF

###########################################
# Start the whole stack
###########################################

cd /opt/app
docker compose up -d

echo "========================================="
echo "Environment: ${environment}"
echo "Portainer UI on :9000 (shows all containers below)"
echo "Tier1 (web) on :8080, Tier2 (app) on :9090"
echo "Emerging-tech stacks embedded: ${jsonencode(enabled_services)}"
echo "GPU AI workload embedded: ${gpu_enabled}"
echo "All-in-one runtime stack embedded: ${runtime_enabled}"
echo "========================================="
