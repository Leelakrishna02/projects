#!/bin/bash
set -euo pipefail
exec > /var/log/startup-script.log 2>&1
set -x

# Terraform will substitute the git_repo variable here.
GIT_REPO="${git_repo}"
WORKDIR="/opt/iac-setup"
PLAYBOOK_PATH="$WORKDIR/ansible/playbooks/docker_jenkins.yml"
MAX_RETRIES=30
SLEEP_INTERVAL=5

apt_wait_for_lock() {
  retries=0
  while fuser /var/lib/dpkg/lock >/dev/null 2>&1 || fuser /var/lib/apt/lists/lock >/dev/null 2>&1 || fuser /var/cache/apt/archives/lock >/dev/null 2>&1; do
    if [ "$retries" -ge "$MAX_RETRIES" ]; then
      echo "apt lock not released after $((MAX_RETRIES * SLEEP_INTERVAL))s, exiting"
      return 1
    fi
    sleep "$SLEEP_INTERVAL"
    retries=$((retries + 1))
  done
}

echo "Startup script beginning: $(date) - git_repo=${git_repo}"

if ! apt_wait_for_lock; then
  echo "Failed waiting for apt locks"
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
# install base packages and ansible via apt for reliability
apt-get install -y git python3 python3-pip curl software-properties-common ansible || true

# fallback: ensure pip ansible if apt package isn't available or failed
if ! command -v ansible-playbook >/dev/null 2>&1; then
  pip3 install --no-cache-dir --upgrade pip
  pip3 install --no-cache-dir ansible
fi

echo "Packages installed. ansible-playbook=$(command -v ansible-playbook || echo missing)"

# Clone repo if provided
if [ -n "$GIT_REPO" ]; then
  rm -rf "$WORKDIR"
  mkdir -p "$WORKDIR"
  echo "Cloning $GIT_REPO into $WORKDIR"
  if ! git clone "$GIT_REPO" "$WORKDIR"; then
    echo "Git clone failed"
    exit 1
  fi
else
  echo "No GIT_REPO provided; skipping clone."
fi

# Run ansible playbook if found
if [ -f "$PLAYBOOK_PATH" ]; then
  echo "Running ansible playbook: $PLAYBOOK_PATH"
  ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -c local "$PLAYBOOK_PATH" || {
    rc=$?
    echo "Ansible playbook failed with exit $rc"
    exit $rc
  }
  echo "Ansible playbook completed"
else
  echo "Playbook not found at $PLAYBOOK_PATH; nothing to run"
fi

echo "Startup script finished: $(date)"
