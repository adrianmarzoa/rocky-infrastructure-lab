#!/bin/bash
#
# boot-ctrl.sh - Installs Ansible and git in the control node
# Usage: boot-ctrl.sh

set -eu

dnf -qy install ansible-core epel-release sshpass

# If vagrant user in ctrl node doestn't have a ssh key pair, we create it
KEY="/home/vagrant/.ssh/ssh_ed25519"

if [[ ! -f "${KEY}" ]]; then
    sudo -u vagrant ssh-keygen -t ed25519 -N "" -f "${KEY}"
fi

for host in "$@"; do
    sudo -u vagrant sshpass -p "vagrant" ssh-copy-id -o StrictHostKeyChecking=no -i "${KEY}.pub" vagrant@"${host}"
done