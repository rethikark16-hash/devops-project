#!/usr/bin/env bash
# Reproduces the server setup on a fresh Ubuntu VM.
# Usage (from repo root): sudo ./scripts/setup.sh
set -euo pipefail

[ "$EUID" -eq 0 ] || { echo "Please run with sudo"; exit 1; }
REPO="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Installing packages"
apt-get update -y
apt-get install -y nginx git curl openssh-server ufw python3 dnsutils net-tools

echo "==> Creating service user and directories"
id webapp &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin webapp
mkdir -p /opt/webapp/{app,config,logs}

echo "==> Deploying app and config"
cp "$REPO/app/app.py" /opt/webapp/app/
[ -f /opt/webapp/config/app.env ] || cp "$REPO/config/app.env.example" /opt/webapp/config/app.env
cp "$REPO/config/webapp.service" /etc/systemd/system/
cp "$REPO/config/nginx-webapp.conf" /etc/nginx/sites-available/webapp
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default
chown -R webapp:webapp /opt/webapp
chmod 750 /opt/webapp
chmod 640 /opt/webapp/config/app.env

echo "==> Starting services"
systemctl daemon-reload
systemctl enable --now webapp
nginx -t
systemctl restart nginx

echo "==> Configuring firewall (SSH first so we don't lock ourselves out)"
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo "==> Hardening SSH (make sure your public key is installed first!)"
cp "$REPO/config/sshd-hardening.conf" /etc/ssh/sshd_config.d/01-hardening.conf
sshd -t
systemctl restart ssh

echo "==> Done. Test with: curl http://localhost/health"
