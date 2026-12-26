#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <user@cp-ip> [cluster-name]"
  exit 1
fi

TARGET="$1"
CLUSTER_NAME="${2:-k8s-lab}"
DEST="$HOME/.kube/config-${CLUSTER_NAME}"

mkdir -p "$HOME/.kube"
echo "Fetching kubeconfig from $TARGET -> $DEST"
scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "${TARGET}:~/.kube/config" "$DEST"
chmod 600 "$DEST"
# Unique user name per cluster, otherwise merged kubeconfigs share the first "kubernetes-admin" credentials.
sed -e "s/^- name: kubernetes-admin\$/- name: kubernetes-admin-${CLUSTER_NAME}/" \
    -e "s/^    user: kubernetes-admin\$/    user: kubernetes-admin-${CLUSTER_NAME}/" "$DEST" > "${DEST}.tmp" && mv "${DEST}.tmp" "$DEST"
chmod 600 "$DEST"

echo ""
echo "Done! Use it with:"
echo "  export KUBECONFIG=$DEST"
echo "  kubectl get nodes"
