#!/bin/bash
cd "$(dirname "$0")/.."
IPS=$(terraform -chdir=terraform output -json server_public_ips | python3 -c "import sys,json; print(' '.join(json.load(sys.stdin)))")
{
  echo "[web]"
  i=1
  for ip in $IPS; do
    echo "server$i ansible_host=$ip"
    i=$((i+1))
  done
  echo
  echo "[web:vars]"
  echo "ansible_user=ubuntu"
  echo "ansible_ssh_private_key_file=~/.ssh/techfest-key.pem"
  echo "ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'"
} > ansible/inventory.ini
echo "inventory.ini written"
