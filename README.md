# Rocky Infraestructure Lab

A multi-node 3-tier platform on Linux on Rocky Linux 9, automation with Ansible and monitoring with Checkmk. Built to recreate real world system administration covering automation, security, monitoring and backups.

## Architecture

- **web01**: Apache (reverse proxy) + Tomcat
- **db01**: MariaDB
- **mon01**: Checkmk, logs and backup
- **ctrl01**: Ansible control node (runs the playbooks)

Everything is provisioned with Vagrant and configured with Ansible.

Check [Architecture Documentation](docs/architecture.md) for full architecture explanation.
Check [Troubleshooting Documentation](docs/troubleshooting.md) for technical issues encountered and diagnostic procedures.

## Technology Stack

| Category | Technology |
|---|---|
| Operating System | Rocky Linux 9 |
| Virtualization | Oracle VirtualBox |
| VM Provisioning | Vagrant |
| Configuration Management | Ansible |
| Web Server | Apache HTTP Server |
| Application Server | Apache Tomcat 9 |
| Runtime | OpenJDK 17 |
| Database | MariaDB |
| Monitoring | Checkmk Community |
| Centralized Logging | rsyslog |
| Backup Transfer | rsync and OpenSSH |
| Backup Scheduling | systemd timers |
| Version Control | Git and GitHub |


## Implemented features

### Infrastructure Provisioning
- Four Rocky Linux 9 virtual machines provisioned with Vagrant.
- Static private IP addressing.
- Automated hostname resolution.
- Ansible control node with SSH public-key authentication.

### Linux System Administration and Security
- Common baseline configuration automated with Ansible.
- SELinux enforcing mode.
- Firewalld configuration and restricted service access.
- SSH hardening and public-key authentication.
- Automated security updates using DNF Automatic.

### Web and Database Services
- Apache HTTP Server configured as a reverse proxy.
- Apache Tomcat 9 hosting a demonstration JSP application.
- MariaDB configured with restricted application access.
- Dedicated database accounts and permissions.

### Monitoring and Centralized Logging
- Checkmk Community deployed on `mon01`.
- All four infrastructure nodes monitored through Checkmk agents.
- Centralized rsyslog configuration using TCP forwarding.
- Remote logs stored on the monitoring server.

### Backup Management
- Automated `/etc` configuration backups.
- MariaDB database exports using `mysqldump`.
- Gzip compression.
- Secure backup transfers using rsync over SSH.
- Centralized backup storage on `mon01`.
- Daily backup scheduling through systemd timers.


## Installation

### Prerequisites

The following software is required in the host machine:

- Virtualbox
- Vagrant
- Git
- Visual Studio Code or similar (recommended)

### 1. Clone the repository

```bash
git clone https://github.com/adrianmarzoa/rocky-infrastructure-lab
```

### 2. Start the infrastructure

Provision the infrastructure from the root project folder:

```bash
vagrant up
```

You can check de infrastructure status:

```bash
vagrant status
```

### 3. Access the Ansible control node

Connect to the control node:

```bash
vagrant ssh ctrl01
```

Go to the main proyect shared folder:

```bash
cd /vagrant/ansible
```

### 4. Install Ansible dependencies

Install the required ansible collections:

```bash
ansible-galaxy collection install -r requirements.yml
```

Check the installed collections:

```bash
ansible-galaxy collection list
```

### 5. Verify Ansible connectivity

Reset the actual db vault.yml to avoid password:

```bash
rm group_vars/db/vault.yml
```

Check the Ansible inventory:

```bash
ansible-inventory --graph
```

Check the Ansible connectivity with managed hosts:

```bash
ansible all -m ping
```

### 6. Create encrypted infrastructure passwords file

vault_db_appuser_password: Password of the appuser user in MariaDB in db01 (used by the app in web01 to connect to the database).
vault_backup_db_user_password: Password of the backup user in MariaDB in db01 (used by db01 to make its backups).

```bash
cat << 'EOF' > group_vars/db/vault.yml
vault_db_appuser_password: "CHANGE"
vault_backup_db_user_password: "CHANGE"
EOF
```

IMPORTANT: Change the passwords to secure ones before continue.

Encrypt the file:

```bash
ansible-vault encrypt group_vars/db/vault.yml
```

From now the password to access the file is neccesary to launch playbooks.

### 7. Deploy the infrastructure provisioning

Apply the ansible playbooks from the control node:

```bash
ansible-playbook site.yml --ask-vault-password
```

### 8. Access the services

Search for this services in the web explorer:

- Web application: `http://192.168.56.12`
- Checkmk monitoring: `http://192.168.56.13/monitoring`

### 9. Stop and destroy the infrastructure

Stop all virtual machines:

```bash
vagrant halt
```

Destroy all virtual machines:

```bash
vagrant destroy
```

IMPORTANT: Destroying the infrastructure will remove their virtual disks and locally stored data, including backups. Export any data you need before destroying the environment.


## Project Status

The core infrastructure deployment, configuration management, monitoring, centralized logging and scheduled backup workflows have been implemented.

Future improvements:

- Automated backup retention and expiration.
- Bash and Python health checks integrated with Checkmk.
- GitHub Actions CI workflows.
