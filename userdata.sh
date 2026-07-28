#!/bin/bash

set -e

###########################################
# Update System
###########################################

apt-get update -y

###########################################
# Mount Persistent Data Volume (GCP Filestore - NFS)
# This is what makes the instance "cattle":
# the VM itself is disposable, but database
# data lives on Filestore (NFS share) and
# survives instance termination/replacement
# by the MIG.
###########################################

apt-get install -y nfs-common

mkdir -p /mnt/runtime-data

# GCP Filestore NFS endpoint format:
# <filestore_ip>:/<file_share_name>
echo "${filestore_ip}:/${file_share_name} /mnt/runtime-data nfs defaults,vers=3,proto=tcp,nolock,timeo=600 0 0" >> /etc/fstab

mount -a -t nfs || mount -t nfs -o vers=3 ${filestore_ip}:/${file_share_name} /mnt/runtime-data

mkdir -p /mnt/runtime-data/mysql /mnt/runtime-data/mariadb /mnt/runtime-data/postgres /mnt/runtime-data/mongodb /mnt/runtime-data/redis /mnt/runtime-data/jupyter

###########################################
# Install Docker & Docker Compose (official Docker repo,
# so the docker-compose-plugin package is guaranteed to exist)
###########################################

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

# GCP Ubuntu images create the user specified in the ssh-keys
# metadata (azureuser in our Terraform), not "ubuntu" like AWS AMIs.
usermod -aG docker azureuser

###########################################
# Create Docker Compose Directory
###########################################

mkdir -p /opt/runtime

###########################################
# Create docker-compose.yml
###########################################

cat <<EOF >/opt/runtime/docker-compose.yml

services:

  #################################
  # Runtime Containers
  #################################

  python:
    image: python:3.12
    container_name: python-runtime
    command: sleep infinity
    restart: unless-stopped

  node:
    image: node:22
    container_name: node-runtime
    command: sleep infinity
    restart: unless-stopped

  java:
    image: eclipse-temurin:21
    container_name: java-runtime
    command: sleep infinity
    restart: unless-stopped

  golang:
    image: golang:1.22
    container_name: go-runtime
    command: sleep infinity
    restart: unless-stopped

  #################################
  # Jupyter Notebook
  #################################

  jupyter:
    image: jupyter/base-notebook:latest
    container_name: jupyter-notebook
    restart: unless-stopped

    environment:
      JUPYTER_TOKEN: ${jupyter_token}

    ports:
      - "8888:8888"

    volumes:
      - /mnt/runtime-data/jupyter:/home/jovyan/work

    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  #################################
  # MySQL
  #################################

  mysql:
    image: mysql:8.4
    container_name: mysql-db
    restart: unless-stopped

    environment:
      MYSQL_ROOT_PASSWORD: ${mysql_root_password}
      MYSQL_DATABASE: appdb
      MYSQL_USER: appuser
      MYSQL_PASSWORD: ${mysql_user_password}

    ports:
      - "3306:3306"

    volumes:
      - /mnt/runtime-data/mysql:/var/lib/mysql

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

  #################################
  # MariaDB
  #################################

  mariadb:
    image: mariadb:11
    container_name: mariadb-db
    restart: unless-stopped

    environment:
      MARIADB_ROOT_PASSWORD: ${mariadb_root_password}
      MARIADB_DATABASE: appdb
      MARIADB_USER: appuser
      MARIADB_PASSWORD: ${mariadb_user_password}

    ports:
      - "3307:3306"

    volumes:
      - /mnt/runtime-data/mariadb:/var/lib/mysql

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

  #################################
  # PostgreSQL
  #################################

  postgres:
    image: postgres:17
    container_name: postgres-db
    restart: unless-stopped

    environment:
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: ${postgres_password}
      POSTGRES_DB: appdb

    ports:
      - "5432:5432"

    volumes:
      - /mnt/runtime-data/postgres:/var/lib/postgresql/data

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

  #################################
  # MongoDB
  #################################

  mongodb:
    image: mongo:8
    container_name: mongodb
    restart: unless-stopped

    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: ${mongodb_password}

    ports:
      - "27017:27017"

    volumes:
      - /mnt/runtime-data/mongodb:/data/db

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

  #################################
  # Redis
  #################################

  redis:
    image: redis:8
    container_name: redis
    restart: unless-stopped

    command: redis-server --appendonly yes

    ports:
      - "6379:6379"

    volumes:
      - /mnt/runtime-data/redis:/data

    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 10s
      retries: 3

    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  #################################
  # Nginx
  #################################

  nginx:
    image: nginx:latest
    container_name: nginx-server
    restart: unless-stopped

    ports:
      - "8080:80"

    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  #################################
  # Apache HTTP Server
  #################################

  httpd:
    image: httpd:2.4
    container_name: apache-server
    restart: unless-stopped

    ports:
      - "8081:80"

    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  #################################
  # Apache Tomcat
  #################################

  tomcat:
    image: tomcat:11-jdk21
    container_name: tomcat-server
    restart: unless-stopped

    ports:
      - "8082:8080"

    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  #################################
  # WildFly (JBoss)
  #################################

  wildfly:
    image: quay.io/wildfly/wildfly:latest
    container_name: wildfly-server
    restart: unless-stopped

    ports:
      - "8083:8080"

    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

EOF

###########################################
# Start Containers
###########################################

cd /opt/runtime

docker compose up -d

echo "========================================="
echo "Runtime Containers Ready"
echo "Database Containers Ready"
echo "Web Server Containers Ready"
echo "Jupyter Notebook Ready (port 8888)"
echo "========================================="