# Proxmox Kubernetes Certification Homelab

Provision reproducible multi-node Kubernetes clusters on a **Proxmox VE cluster** using **Terraform (`bpg/proxmox`)** and **Cloud-init** (no Ansible required).

Designed for practicing **CKA**, **CKAD**, **CKS**, **CKNE (Certified Kubernetes Network Engineer)**, and **CNPE**.

## Prerequisites

1. **Proxmox VE 8.x** cluster (single node or multi-node).
2. A Proxmox API token (recommended) with VM/Storage/SDN privileges, plus SSH agent access to Proxmox (`proxmox_ssh_username = "root"`) for uploading cloud-init snippets.
3. A Proxmox datastore with **`snippets`** content type enabled (e.g., `local` -> Datacenter -> Storage -> `local` -> Edit -> Content -> add `Snippets`).
4. Local tools: `terraform >= 1.5`, `ssh`, `scp`, `jq`, `make`.

## Quick Start

```bash
cd proxmox
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your Proxmox endpoint, token, node names, and network

make init
make up PROFILE=ckne       # or: standard | ha | cks
```

Fetch `kubeconfig` to your machine:

```bash
make kubeconfig PROFILE=ckne
export KUBECONFIG=~/.kube/config-k8s-ckne
kubectl get nodes -o wide
```

## Study Profiles (`profiles/`)

| Profile | Topology | CNI | Highlights |
|---|---|---|---|
| `standard` | 1 CP + 2 Workers | Calico | Fast CKA / CKAD / general study |
| `ha` | 3 CP + 2 Workers + Jumpbox | Cilium | HA control plane, etcd quorum, backup/restore |
| `cks` | 1 CP + 2 Workers + Jumpbox | Cilium | API server audit logging, AppArmor, Trivy |
| `ckne` | 1 CP + 2 Workers + Jumpbox | Cilium + Hubble | eBPF, Hubble observability, Gateway API CRDs, MetalLB |

## Easy Recreation & Manual Practice

- **Full recreation (clean VMs in ~2–3 min)**:
  ```bash
  make destroy PROFILE=ckne && make up PROFILE=ckne
  ```
- **Soft reset (wipe Kubernetes only, keep VMs)**:
  ```bash
  make reset
  ```
- **Manual `kubeadm` practice**: Set `bootstrap_cluster = false` (or `cni = "none"`) in your `.tfvars` to provision VMs with `containerd` and `kubeadm`/`kubelet`/`kubectl` ready for manual `kubeadm init` and `kubeadm join`.
