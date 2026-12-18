# DevOps Project

A simple Python web app deployed on Ubuntu behind an nginx reverse proxy,
secured with SSH key login and a firewall, monitored by a health-check script,
and fully reproducible with one setup script.

## Purpose
Show a complete DevOps workflow: server setup, deployment, security,
monitoring, automation and Git-based collaboration.

## Architecture

    Client (browser / curl)
            |
            v
    ufw firewall (allows 22, 80, 443 only)
            |
            v
    nginx :80  (reverse proxy)
            |
            v
    Python app 127.0.0.1:5000  (systemd service, user: webapp)

    scripts/monitor.sh --> checks disk, memory, CPU and /health

| Component | Details |
|---|---|
| App | `app/app.py`, listens on 127.0.0.1:5000, `/health` returns 200 OK |
| Service | `config/webapp.service`, runs as dedicated user `webapp`, auto-restarts |
| Proxy | `config/nginx-webapp.conf`, forwards port 80 to the app |
| Settings | `/opt/webapp/config/app.env` (not committed; example in `config/app.env.example`) |
| Security | SSH keys only (`config/sshd-hardening.conf`), ufw allows 22/80/443 |
| Monitoring | `scripts/monitor.sh`, timestamped logs, warns at 80% thresholds |

## Repository layout

    app/        application code
    config/     systemd, nginx, ssh and env configs
    scripts/    setup.sh and monitor.sh
    docs/       troubleshooting and merge-conflict write-ups

## Setup (fresh Ubuntu VM)

    git clone git@github.com:rethikark16-hash/devops-project.git
    cd devops-project
    sudo ./scripts/setup.sh
    curl -i http://localhost/health

Note: add your SSH public key to the machine before running setup.sh,
because it disables password login.

## Monitoring

    ./scripts/monitor.sh

Logs go to `logs/monitor.log`. Output looks like:

    2026-12-18 08:48:09 [INFO] Disk usage is 2%
    2026-12-18 08:48:09 [INFO] App healthy (HTTP 200)

## Documentation
- [Troubleshooting](docs/troubleshooting.md)
- [Merge conflict](docs/merge-conflict.md)

## Git workflow
Feature branches (`feature/monitoring`, `feature/troubleshooting-docs`)
merged via pull requests, one planned merge conflict resolved, and release
tagged `v1.0`.
