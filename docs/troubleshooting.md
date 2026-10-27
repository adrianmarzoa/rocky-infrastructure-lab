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

