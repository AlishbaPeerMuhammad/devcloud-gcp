#!/bin/bash

set -e

###########################################
# Update System & Install Docker
# (The VM itself is disposable "cattle" —
# all it does is run Docker and start the
# app container. No app logic lives on the
# host itself.)
###########################################

apt-get update -y
apt-get install -y docker.io

systemctl enable docker
systemctl start docker

# GCP Ubuntu images create the user specified in the ssh-keys
# metadata (azureuser in our Terraform), not "ubuntu" like AWS AMIs.
usermod -aG docker azureuser

###########################################
# Run the App Container
###########################################

docker run -d \
  --name "${container_name}" \
  --restart unless-stopped \
  -p ${host_port}:${container_port} \
  ${container_image}

echo "========================================="
echo "Container '${container_name}' running from image ${container_image}"
echo "========================================="