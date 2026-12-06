## Issue 001: Ansible is being run in a world writable directory

### Symptoms
Ansible throws an error showing us that is ignoring /vagrant/ansible folder as an ansible.cfg source because it is a world writable directory.

### Cause
Because of security Ansible don't let us have ansible.cfg in a folder with world write permissions.

### Resolution
Stablish the common vagrant shared folder with only owner write permissions in the vagrant file.
`config.vm.synced_folder ".", "/vagrant", mount_options: ["dmode=755", "fmode=644"]`

### Verification
`vagrant ssh ctrl01`
`cd /vagrant/ansible && ansible all -m ping`
Ansible can read the config file without errors.

## Issue 002: Playbook syntax check failed because anisble.posix

### Symptoms
When doing `cd /vagrant/ansible && ansible-playbook site.yml --syntax-check` in the control node, anisble.posix collection was not found.

### Cause
ansible.posix collection was not installed

### Resolution
We create the ansible requirements.yml file and add the ansible.posix collection with compatible version 1.5.0

### Verification
Syntax check was ok.

## Issue 003: Vagrant failed to mount the shared folder

### Symptoms
When doing `vagrant up` throws error: /sbin/mount.vboxsf: mounting failed with the error: No such device

### Cause
The RockyLinux image installed in the infrasturcture has a very new kernel. VirtualBox is installing VirtualBox Guest Additions in version 7.2.4 which are an old version for this kernel. The system failed when compiling the Guest Additions.

### Resolution
Change vagrant folder sharing system to `rsync` instead of `vboxsf`. We can activate change detection with:
```bash
vagrant rsync-auto
```

### Verification
`vagrant up`.

No errors.

`vagrant ssh ctrl01`
`cd /vagrant/ansible`.

We are able to access the folder.

## Issue 004: Unable to start service mariadb

### Symptoms
When ansible reaches the task to start and enable mariadb-server it fails with error.
```
Unable to start service mariadb: Job for mariadb.service failed because the control process exited with error code.\nSee \"systemctl status mariadb.service\" and \"journalctl -xeu mariadb.service\" for details.\n
```

We checked the service status and got error in the /var/lib/mysql directory initialization.

```bash
systemctl status mariadb.service
Loaded: loaded (/usr/lib/systemd/system/mariadb.service; enabled; preset: disabled) Active: failed
Process: 11081 ExecStartPre=/usr/libexec/mariadb-prepare-db-dir mariadb.service (code=exited, status=1/FAILURE)
```

We tried to initialize the directory manually to see what happens.

```bash
/usr/libexec/mariadb-prepare-db-dir mariadb.service
Database MariaDB is not initialized, but the directory /var/lib/mysql is not empty, so initialization cannot be done.
```

### Cause
During a previous mariadb installation, the /var/lib/mysql directory was created and already exists but the initialization was half-finished.

### Resolution
Access the machine and set aside temporarily the problematic directory.
`mv /var/lib/mysql /var/lib/mysql.bak`
Now we launch the playbook again to let the mariadb service initialize the directory correctly.

### Verification
The ansible task starts mariadb-server correctly.

```bash
ss -lntp
LISTEN 0      80     192.168.56.11:3306      0.0.0.0:* 
```

## Issue 005: Apache throws 503 when accesing to apache port 80

### Symptoms

```bash
curl -I http://127.0.0.1:80
HTTP/1.1 503 Service Unavailable
Date: Tue, 10 Nov 2026 19:50:04 GMT
Server: Apache/2.4.62 (Rocky Linux)
Connection: close
Content-Type: text/html; charset=iso-8859-1
```

### Cause
Selinux was denying apache to connect with tomcat.

Apache valitation task was successfully executed.
`httpd -t`

Tomcat was working correctly.

```bash
curl -I http://127.0.0.1:8080
HTTP/1.1 404 
Content-Type: text/html;charset=utf-8
Content-Language: en
Content-Length: 683
Date: Tue, 10 Nov 2026 19:55:13 GMT
```

So the problem had to be in the tcp connection that apache establishes with tomcat.
There is a command called `ausearch` to check audit logs, we look for selinux logs and in this case httpd service. Then we redirect the output to `audit2why` to analyze the output.
```
sudo ausearch -m AVC -c httpd | audit2why
type=AVC msg=audit(1794337945.427:15353): avc:  denied  { name_connect } for  pid=51996 comm="httpd" dest=8080 scontext=system_u:system_r:httpd_t:s0 tcontext=system_u:object_r:http_cache_port_t:s0 tclass=tcp_socket permissive=0

        Was caused by:
        One of the following booleans was set incorrectly.
        Description:
        Allow httpd to can network connect

        Allow access by executing:
        # setsebool -P httpd_can_network_connect 1
        Description:
        Allow httpd to can network relay

        Allow access by executing:
        # setsebool -P httpd_can_network_relay 1
```
This verifies that selinux is blocking the connection between apache and tomcat.

### Resolution
Analyzing `httpd_can_network_connect ` and `httpd_can_network_relay` sebooleans, the most specific rule is `httpd_can_network_relay` so first we check that rule.

Check that is not enabled:


```bash
sudo getsebool httpd_can_network_relay
httpd_can_network_relay --> off
```

Enable the rule with an ansible task to persist the rule to 'on':

```bash
- name: Allow apache to relay connections
  ansible.posix.seboolean:
    name: httpd_can_network_relay
    state: true
    persistent: true
```

### Verification
Now it redirects to tomcat correctly.
Apache throws 404 because there's no app running.

```bash
curl -I http://127.0.0.1:80
HTTP/1.1 404 
Date: Tue, 10 Nov 2026 20:52:04 GMT
Server: Apache/2.4.62 (Rocky Linux)
Content-Type: text/html;charset=utf-8
Content-Language: en
Content-Length: 683
```

