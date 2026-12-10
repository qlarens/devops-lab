#!/bin/bash
set -e

BASE_DIR="${1:-.}"
ANSIBLE_DIR="$BASE_DIR/ansible"

SECRETS_FILE="$ANSIBLE_DIR/inventory/group_vars/all/secrets.yml"
if [ ! -f "$SECRETS_FILE" ]; then
    echo "Error: $SECRETS_FILE not found."
    echo "Create it from the example: cp $SECRETS_FILE.example $SECRETS_FILE"
    exit 1
fi

echo "==> Installing Ansible collections"
ansible-galaxy collection install -r "$ANSIBLE_DIR/requirements.yml"

echo "==> Starting the ansible playbook in $ANSIBLE_DIR"
if [ -d "$ANSIBLE_DIR" ]; then
    (cd "$ANSIBLE_DIR" && ansible-playbook -i inventory playbooks/app-node-playbook.yml playbooks/jenkins-node-playbook.yml)
else
    echo "Error: Directory $ANSIBLE_DIR not found"
    exit 1
fi
