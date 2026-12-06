# Architecture

## 1. Description
Rocky Infraestructure Lab is a virtualized multi node 3 tier environment created to demonstrate Linux system administration, service deployment, monitoring, centralized logging and backup automation.

A multi-node 3-tier platform on Linux on Rocky Linux 9, automation with Ansible and monitoring with Checkmk. Built to recreate real world system administration covering automation, security, monitoring and backups.

The infrastructure runs on Rocky Linux 9 on all nodes and they are managed by Vagrant and Virtualbox. Ansible is used as the provisioning automation tool of the nodes.

The environment consists of four nodes connected with a host only private network.

## 2. Infrastructure Topology

| Hostname | IP Address | vCPUs | RAM | Main Responsibilities |
|---|---|---|---|---|
| ctrl01 | 192.168.56.10 | 1 | 1 GB | Ansible control node |
| web01 | 192.168.56.11 | 2 | 2 GB | Apache HTTP Server and Tomcat |
| db01 | 192.168.56.12 | 1 | 1 GB | MariaDB db server |
| mon01 | 192.168.56.13 | 2 | 2 GB | Checkmk, centralized logging and backup storage |

## 3. Network Architecture

The infrastructure uses a VirtualBox host-only network:

- Network: `192.168.56.0/24`
- enp0s8 interface: Private connection between host and nodes. NET: `192.168.56.x/24`
- enp0s3 interface: NAT and internet connection. NET: `10.0.2.x/24`
- Static IP addressing for nodes.
- Hostname resolution configured through `/etc/hosts`.

### Network Flows

| Source | Destination | Protocol / Port | Purpose |
|---|---|---|---|
| Administrator | All nodes | SSH / TCP 22 | Remote administration |
| Clients | web01 | HTTP / TCP 80 | Web application access |
| Apache | Tomcat (web01) | HTTP / TCP 8080 | Reverse proxy communication |
| web01 | db01 | MariaDB / TCP 3306 | Database access |
| mon01 | All nodes | Checkmk agent / TCP 6556 | Infrastructure monitoring |
| ctrl01, web01, db01 | mon01 | rsyslog / TCP 514 | Centralized log forwarding |
| ctrl01, web01, db01 | mon01 | SSH / TCP 22 | Backup transfer using rsync over SSH |

Firewall rules restrict access to infrastructure services depending of their sources.

## 4. Infrastructure Components

### Ansible Automation

Ansible runs from `ctrl01` and manages the configuration of all infrastructure nodes.

The project uses roles to separate responsibilities and maintain a modular configuration.

The automation follows these principles:

- Role-based configuration management.
- Separation of infrastructure responsibilities.
- Inventory-driven host targeting.
- Ansible Vault for sensitive variables.
- Idempotent task execution.
- Configuration validation before deployment.

```text
ansible/
├── group_vars/
├── roles/
│   ├── common/
│   ├── db/
│   ├── web/
│   ├── monitoring/
│   ├── checkmk_agent/
│   ├── rsyslog_server/
│   ├── rsyslog_client/
│   ├── backup/
│   └── backup_server/
├── tests/
├── inventory.ini
└── requirements.yml
```

### Web

`web01` runs:

- Apache HTTP Server as a reverse proxy.
- Apache forwards HTTP requests to Tomcat.
- Tomcat hosts a demonstration JSP application.
- Java OpenJDK 17 provides the application runtime.

### Database

`db01` runs MariaDB.

The database server:

- Hosts the `appdb` application database.
- Accepts application connections from `web01`.
- Uses an app user with restricted privileges.
- Uses a backup user for database exports.

### Monitoring and Logging

`mon01` provides centralized monitoring and logging:

- Checkmk Community monitors all four infrastructure nodes.
- Checkmk agents expose host monitoring data.
- rsyslog receives logs from `ctrl01`, `web01` and `db01` over TCP.
- Remote logs are stored under `/var/log/remote/`.

### Backup Infrastructure

`mon01` also provides centralized backup storage under `/var/backups/`.

Backup clients:

- Generate compressed `/etc` archives.
- Generate MariaDB database dumps on `db01`.
- Transfer backup files using rsync over SSH.
- Use dedicated SSH keys for authentication.

The centralized directory structure follows this pattern:

```text
/var/backups/
├── ctrl01/
│   └── etc/
├── web01/
│   └── etc/
└── db01/
    ├── etc/
    └── db/
```

Backups are scheduled daily at 02:00 AM with systemd timers.

## 5. Security Architecture

The infrastructure implements this security controls:

- SELinux enabled in enforcing mode.
- Firewalld enabled on all nodes, restricted access to the services.
- SSH root login disabled.
- SSH password authentication disabled, only allowed public-key authentication.
- Dedicated service accounts with limited privileges.
- MariaDB app and backup users with separate permissions.
- Ansible Vault for sensitive Ansible variables.

## 6. Infrastructure Principles

The project follows these design principles:

1. **Infrastructure as Code:** Vagrant defines virtual machine provisioning and Ansible manages operating system configuration.
2. **Configuration Management:** infrastructure changes are implemented through  Ansible roles.
3. **Idempotency:** repeated Ansible executions should not introduce unnecessary changes.
4. **Separation of Responsibilities:** each virtual machine has a defined infrastructure role.
5. **Least Privilege:** service accounts and network access are restricted to operational requirements.
6. **Centralization:** monitoring, logging and backup storage are managed from `mon01`.
