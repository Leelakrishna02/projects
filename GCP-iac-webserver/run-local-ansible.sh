#!/usr/bin/env bash
set -euo pipefail

SSH_USER="${1:-ubuntu}"
SSH_KEY_PATH="${2:-$HOME/.ssh/id_rsa}"

# get external IP from terraform outputs (requires outputs.tf with instance_external_ip)
IP=$(terraform output -raw instance_external_ip)

echo "Waiting for SSH on ${IP}:22..."
for i in {1..30}; do
  if nc -z "$IP" 22 2>/dev/null; then
    echo "SSH is up"
    break
  fi
  sleep 5
done

echo "Running ansible-playbook against ${IP}"
ansible-playbook -i "${IP}," -u "$SSH_USER" --private-key "$SSH_KEY_PATH" ansible/playbooks/docker_jenkins.yml
