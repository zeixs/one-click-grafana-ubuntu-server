#!/bin/bash
set -e

echo "=================================================="
echo "   Prometheus + Node Exporter + Grafana Installer "
echo "=================================================="

# --- Prompt for variables ---
read -rp "Enter your server IP (e.g., 192.168.1.10): " SERVER_IP
read -rp "Enter Grafana admin username [default: admin]: " GF_USER
GF_USER=${GF_USER:-admin}
read -rp "Enter Grafana admin password [default: admin]: " GF_PASS
GF_PASS=${GF_PASS:-admin}

echo "[*] Updating system..."
sudo apt update -y && sudo apt upgrade -y

echo "[*] Installing dependencies..."
sudo apt install -y wget curl tar ufw gnupg2 software-properties-common

# ============================
# 1. Install Node Exporter
# ============================
NODE_EXPORTER_VERSION="1.8.2"
echo "[*] Installing Node Exporter v${NODE_EXPORTER_VERSION}..."

cd /tmp
wget -q https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VERSION}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz
tar xvf node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz
sudo cp node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64/node_exporter /usr/local/bin/

# Create node_exporter user
id -u node_exporter &>/dev/null || sudo useradd -rs /bin/false node_exporter

# Create systemd service
sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<EOF
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=default.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter

# ============================
# 2. Install Prometheus
# ============================
PROMETHEUS_VERSION="2.54.1"
echo "[*] Installing Prometheus v${PROMETHEUS_VERSION}..."

cd /tmp
wget -q https://github.com/prometheus/prometheus/releases/download/v${PROMETHEUS_VERSION}/prometheus-${PROMETHEUS_VERSION}.linux-amd64.tar.gz
tar xvf prometheus-${PROMETHEUS_VERSION}.linux-amd64.tar.gz

# Create Prometheus user
id -u prometheus &>/dev/null || sudo useradd -rs /bin/false prometheus

# Directories
sudo mkdir -p /etc/prometheus /var/lib/prometheus

# Copy binaries
sudo cp prometheus-${PROMETHEUS_VERSION}.linux-amd64/prometheus /usr/local/bin/
sudo cp prometheus-${PROMETHEUS_VERSION}.linux-amd64/promtool /usr/local/bin/

# Copy configs
sudo cp -r prometheus-${PROMETHEUS_VERSION}.linux-amd64/consoles /etc/prometheus
sudo cp -r prometheus-${PROMETHEUS_VERSION}.linux-amd64/console_libraries /etc/prometheus

# Prometheus config
sudo tee /etc/prometheus/prometheus.yml > /dev/null <<EOF
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['${SERVER_IP}:9090']

  - job_name: 'node_exporter'
    static_configs:
      - targets: ['${SERVER_IP}:9100']
EOF

# Permissions
sudo chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus

# Systemd service
sudo tee /etc/systemd/system/prometheus.service > /dev/null <<EOF
[Unit]
Description=Prometheus
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
ExecStart=/usr/local/bin/prometheus \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/var/lib/prometheus \
  --web.console.templates=/etc/prometheus/consoles \
  --web.console.libraries=/etc/prometheus/console_libraries

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now prometheus

# ============================
# 3. Install Grafana
# ============================
echo "[*] Installing Grafana..."

wget -q -O - https://packages.grafana.com/gpg.key | sudo gpg --dearmor -o /usr/share/keyrings/grafana.gpg
echo "deb [signed-by=/usr/share/keyrings/grafana.gpg] https://packages.grafana.com/oss/deb stable main" | \
  sudo tee /etc/apt/sources.list.d/grafana.list > /dev/null

sudo apt update
sudo apt install -y grafana

# Configure Grafana credentials
sudo systemctl enable --now grafana-server

# Set initial admin user/pass via env
sudo tee /etc/grafana/provisioning/admin.env > /dev/null <<EOF
GF_SECURITY_ADMIN_USER=${GF_USER}
GF_SECURITY_ADMIN_PASSWORD=${GF_PASS}
EOF

sudo systemctl restart grafana-server

# ============================
# 4. Firewall
# ============================
echo "[*] Configuring UFW firewall (allow SSH, Grafana 3000, Prometheus 9090, Node Exporter 9100)..."
sudo ufw allow OpenSSH
sudo ufw allow 3000/tcp
sudo ufw allow 9090/tcp
sudo ufw allow 9100/tcp
sudo ufw --force enable

# ============================
# Done
# ============================
echo "=================================================="
echo " Installation completed!"
echo " Prometheus   : http://${SERVER_IP}:9090"
echo " Node Exporter: http://${SERVER_IP}:9100/metrics"
echo " Grafana      : http://${SERVER_IP}:3000"
echo " Grafana login: ${GF_USER} / ${GF_PASS}"
echo "=================================================="
