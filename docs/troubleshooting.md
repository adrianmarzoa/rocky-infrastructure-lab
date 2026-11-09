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
When we installed an older image of RockyLinux in another proyect in Virtualbox. Someway VBGuest Additions became outdated or uninstalled.

### Resolution
`vagrant plugin install vagrant-vbguest`. This plugin allows Vagrant to fix VBGuest Additions problems, checking VBox version and installing compatible versions.

### Verification
`vagrant up`. No errors.
`vagrant ssh ctrl01`
`cd /vagrant`. Can access the folder.
`