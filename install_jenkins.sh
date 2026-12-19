#!/bin/bash

# ============================================
# CloudThat Academy
# Jenkins LTS Installation Script
# Ubuntu 24.04 + Java 21
# ============================================

set -e

echo "=========================================="
echo " Starting Jenkins LTS Installation"
echo " CloudThat Academy - DevOps Lab"
echo "=========================================="

# Step 1: Install required packages and Java 21
echo "[1/7] Installing prerequisites..."

sudo apt-get update
sudo apt-get install -y wget fontconfig openjdk-21-jre

# Step 2: Locate Java 21
echo "[2/7] Configuring Java 21..."

JAVA21_BIN=$(find /usr/lib/jvm -type f \
  -path '*/java-21*/bin/java' -print -quit)

if [ -z "$JAVA21_BIN" ]; then
    echo "ERROR: Java 21 installation not found!"
    exit 1
fi

JAVA_HOME="${JAVA21_BIN%/bin/java}"

echo "Java Home: $JAVA_HOME"

sudo update-alternatives --set java "$JAVA21_BIN"

# Step 3: Configure Jenkins repository
echo "[3/7] Adding Jenkins LTS repository..."

sudo mkdir -p /etc/apt/keyrings

sudo wget -q -O /etc/apt/keyrings/jenkins-keyring.asc \
https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
| sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

# Step 4: Update package repository
echo "[4/7] Updating package lists..."

sudo apt-get update

# Step 5: Install Jenkins
echo "[5/7] Installing Jenkins LTS..."

sudo apt-get install -y jenkins

# Step 6: Configure Jenkins to use Java 21
echo "[6/7] Configuring Jenkins Java environment..."

sudo mkdir -p /etc/systemd/system/jenkins.service.d

sudo tee /etc/systemd/system/jenkins.service.d/override.conf > /dev/null <<EOF
[Service]
Environment="JAVA_HOME=$JAVA_HOME"
Environment="JENKINS_JAVA_CMD=$JAVA_HOME/bin/java"
EOF

# Step 7: Enable and start Jenkins
echo "[7/7] Starting Jenkins service..."

sudo systemctl daemon-reload
sudo systemctl enable jenkins
sudo systemctl reset-failed jenkins
sudo systemctl restart jenkins

# Display installation status
echo ""
echo "=========================================="
echo " Jenkins Installation Completed!"
echo "=========================================="

sudo systemctl --no-pager status jenkins || true

echo ""
echo "Java Version:"
java -version

echo ""
echo "Jenkins Initial Admin Password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

echo ""
echo "Access Jenkins using:"
echo "http://YOUR_EC2_PUBLIC_IP:8080"

echo ""
echo "Remember to allow TCP port 8080 in your"
echo "AWS EC2 Security Group."
echo "=========================================="
