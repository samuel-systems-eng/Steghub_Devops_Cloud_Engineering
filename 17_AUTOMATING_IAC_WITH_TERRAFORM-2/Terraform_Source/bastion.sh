#!/bin/bash

set -Eeuo pipefail

# Log user-data execution
exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting Project 17 Bastion instance configuration..."

# Update Ubuntu package index
apt-get update

# Apply available package updates
DEBIAN_FRONTEND=noninteractive apt-get upgrade -y

# Install essential administration and troubleshooting tools
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    ca-certificates \
    curl \
    wget \
    unzip \
    jq \
    git \
    python3 \
    openssh-client \
    dnsutils \
    net-tools

echo "Project 17 Bastion configuration completed successfully."
