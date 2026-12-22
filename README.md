# Apache (httpd) Troubleshooting Script

A Bash script for RHEL-based Linux systems that diagnoses and automatically fixes common Apache (`httpd`) configuration, SELinux, firewall, and service issues.

## What It Checks and Fixes

1. **Package Check** — Verifies `httpd`, `curl`, `firewalld`, and `policycoreutils-python-utils` are installed, installing any missing packages via `dnf`.
2. **Listening Port** — Reads the first `Listen` port from `/etc/httpd/conf/httpd.conf`.
3. **DocumentRoot** — Confirms the configured `DocumentRoot` directory exists.
4. **SELinux Mode** — Checks `getenforce` and attempts to switch to `Enforcing` mode (`setenforce 1`) if inactive.
5. **SELinux File Context** — Ensures `DocumentRoot` carries the `httpd_sys_content_t` context (runs `semanage fcontext` and `restorecon -R` if needed).
6. **SELinux Port Labeling** — Ensures the Apache TCP port is labeled `http_port_t` using `semanage port`.
7. **Firewall (`firewalld`)** — Starts `firewalld`, prints active services and ports, and permanently opens the Apache TCP port if blocked.
8. **Apache Service & Test** — Validates syntax (`httpd -t`), starts `httpd` if stopped, prints service status, and runs `curl -I http://localhost:PORT`.

## Prerequisites

- RHEL 9 (or another RHEL-based distribution using `dnf`, `firewalld`, and SELinux)
- `bash`
- `sudo` / root privileges

## Usage

```bash
chmod +x apache_project.sh
sudo ./apache_project.sh
```

## Notes

- Intended for local/lab troubleshooting — it modifies SELinux rules, `firewalld`, and Apache service state.
- Ensure Linux (`LF`) line endings are kept when cloning or copying from Windows.
