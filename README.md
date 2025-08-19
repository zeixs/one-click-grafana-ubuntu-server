# Prometheus + Grafana + Node Exporter Installer

This repository provides a **single bash script** to install and configure:

- [Prometheus](https://prometheus.io/) (metrics collection)
- [Node Exporter](https://github.com/prometheus/node_exporter) (system metrics)
- [Grafana](https://grafana.com/) (visualization)

on an **Ubuntu server**.

---

## 🚀 Features

- Installs latest stable versions of **Prometheus**, **Node Exporter**, and **Grafana**  
- Sets up **systemd services** (auto-start on boot)  
- Prompts you for:
  - Server IP  
  - Grafana admin username & password  
- Pre-configures Prometheus to scrape itself and Node Exporter  
- Opens firewall ports (SSH, 3000, 9090, 9100) using **UFW**  

---

## 📋 Requirements

- Ubuntu 20.04 / 22.04 / 24.04 (fresh server recommended)  
- `sudo` privileges  
- Internet access (to download packages)  

---

## ⚙️ Installation

1. Download the script:
   ```bash
   wget https://example.com/install_monitoring.sh -O install_monitoring.sh
   ```

2. Make it executable:
   ```bash
   chmod +x install_monitoring.sh
   ```

3. Run the installer:
   ```bash
   ./install_monitoring.sh
   ```

4. During setup you will be prompted for:
   - **Server IP** (e.g., `192.168.1.10`)  
   - **Grafana admin username** (default: `admin`)  
   - **Grafana admin password** (default: `admin`)  

---

## 🔗 Access Services

After installation, access services in your browser:

- **Prometheus** → [http://YOUR_SERVER_IP:9090](http://YOUR_SERVER_IP:9090)  
- **Node Exporter Metrics** → [http://YOUR_SERVER_IP:9100/metrics](http://YOUR_SERVER_IP:9100/metrics)  
- **Grafana** → [http://YOUR_SERVER_IP:3000](http://YOUR_SERVER_IP:3000)  

Default login:  
- **Username:** `admin`  
- **Password:** `admin` (or your chosen one during setup)

---

## 📊 Setup Grafana Dashboard

1. Log in to Grafana (`http://YOUR_SERVER_IP:3000`)  
2. Go to **Connections → Data sources → Add data source → Prometheus**  
   - **URL:** `http://localhost:9090`  
   - Click **Save & test**  
3. Import a prebuilt dashboard:  
   - Go to **Dashboards → New → Import**  
   - Enter Dashboard ID: `1860` (Node Exporter Full)  
   - Select Prometheus as the data source  

---

## 🔒 Security Notes

- UFW firewall is enabled by default, allowing:
  - SSH (`22/tcp`)  
  - Prometheus (`9090/tcp`)  
  - Grafana (`3000/tcp`)  
  - Node Exporter (`9100/tcp`)  
- You can restrict access to trusted IPs:
  ```bash
  sudo ufw delete allow 9090
  sudo ufw allow from <YOUR_IP> to any port 9090 proto tcp
  sudo ufw allow from <YOUR_IP> to any port 3000 proto tcp
  sudo ufw allow from <YOUR_IP> to any port 9100 proto tcp
  ```
