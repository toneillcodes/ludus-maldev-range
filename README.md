# Ludus `MALDEV` Range

A Ludus cyber range configuration for Active Directory, Windows development/reverse-engineering, Elastic telemetry, and offensive testing.  
[!CAUTION]
Disclaimer: This is my first attempt at building a Ludus range, so proceed with caution.

## Architecture & VM Inventory

Total footprint: **5 VMs | 46 GB RAM | 22 vCPUs**

| VM Name | Hostname | VLAN | IP (last octet) | OS / Template | Resources | Role / Purpose |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| `{{ range_id }}-elastic-deb12` | `{{ range_id }}-elastic` | 10 | `.5` | `debian-12-x64-server-template` | 8 GB / 4 vCPU | Elastic stack (`badsectorlabs.ludus_elastic_container`) |
| `{{ range_id }}-ad-dc-win2022` | `{{ range_id }}-DC01` | 10 | `.10` | `win2022-server-x64-template` | 8 GB / 4 vCPU | Primary Domain Controller (`ludus.domain`) |
| `{{ range_id }}-dev-win11` | `{{ range_id }}-DEV` | 10 | `.50` | `win11-22h2-x64-enterprise-template` | 16 GB / 6 vCPU | Domain-joined Windows 11 dev VM (`ludus_dev_win11`) |
| `{{ range_id }}-ws-win11` | `{{ range_id }}-WS` | 10 | `.51` | `win11-22h2-x64-enterprise-template` | 8 GB / 4 vCPU | Domain-joined Windows 11 workstation (`badsectorlabs.ludus_elastic_agent`) |
| `{{ range_id }}-kali` | `{{ range_id }}-kali` | 99 | `.1` | `kali-x64-desktop-template` | 6 GB / 4 vCPU | Kali Linux attack / testing VM |

### Network Defaults

* **Inter-VLAN:** `ACCEPT`
* **WireGuard VLAN:** `ACCEPT`
* **External (Outbound Internet):** `ACCEPT` (toggleable via `toggle-network.sh`)

---

## Prerequisites

### 1. Required Packer Templates

Verify all four templates exist in Ludus before deploying:

```bash
ludus templates list
```

* `debian-12-x64-server-template`
* `win2022-server-x64-template`
* `win11-22h2-x64-enterprise-template`
* `kali-x64-desktop-template`

### 2. Required Ansible Roles & Collections

Ensure the following roles are installed on your Ludus host:

* `badsectorlabs.ludus_elastic_container`
* `badsectorlabs.ludus_elastic_agent`
* `ludus_dev_win11` (custom Chocolatey-based Windows 11 dev/RE tooling role)

### 3. Update Placeholder Passwords

`maldev-range.yml` contains placeholder passwords (`ad_domain_admin_password`, `ad_domain_user_password`, `ad_domain_safe_mode_password`, `ludus_elastic_password`). Update these before deploying—and avoid committing real passwords back to Git.

---

## Quickstart

1. **Clone the repository:**
```bash
git clone https://github.com/toneillcodes/ludus-maldev-range.git
```

2. **Push the range configuration:**
```bash
ludus -r DEV range config set -f maldev-range.yml
```

3. **Deploy the range:**
```bash
ludus -r DEV range deploy
```

4. **Check deployment status:**
```bash
ludus -r DEV range status
```

5. **Disable external internet access, once deploy finishes cleanly:**
```bash
chmod +x toggle-network.sh; ./toggle-network.sh off
```

---

## Toggling Outbound Internet Access

`maldev-range.yml` ships with `external_default: ACCEPT` to allow the deploy steps to complete successfully.  
Use `toggle-network.sh` to toggle outbound internet access and reapply only the network rules:

```bash
# Check current external_default setting
./toggle-network.sh status

# Allow outbound internet (sets external_default: ACCEPT)
./toggle-network.sh on

# Block outbound internet (sets external_default: DROP)
./toggle-network.sh off
```

---

## Repository Contents

* `maldev-range.yml` — Ludus range definition (`MALDEV`)
* `toggle-network.sh` — Helper script to toggle `external_default` and redeploy firewall rules
* `README.md` — This file