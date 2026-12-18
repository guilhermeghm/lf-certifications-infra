#!/usr/bin/env bash
set -euo pipefail

# Soft-resets Kubernetes on all nodes via SSH without destroying Proxmox VMs.
# Requires jq and terraform outputs.

VM_USER="${1:-ubuntu}"

if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq is required."
  exit 1
fi

CP_IPS=$(terraform output -json control_planes | jq -r '.[].ip')
WORKER_IPS=$(terraform output -json workers | jq -r '.[].ip')

for ip in $WORKER_IPS $CP_IPS; do
  if [ "$ip" = "pending-dhcp" ] || [ -z "$ip" ]; then
    echo "Skipping unresolved IP ($ip)"
    continue
  fi
  echo "=== Resetting Kubernetes on $ip ==="
  ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "${VM_USER}@${ip}" \
    "sudo kubeadm reset -f && sudo rm -rf /etc/cni/net.d /var/lib/etcd ~/.kube/config && sudo systemctl restart containerd"
done

echo "=== Soft reset complete! All nodes are clean and ready for manual kubeadm init/join. ==="
