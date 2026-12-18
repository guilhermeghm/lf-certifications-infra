# Linux Foundation & Kubernetes Certifications Lab Infrastructure

Reproducible, fast-to-recreate homelab infrastructure for practicing **Kubernetes & Cloud Native** certifications:

- **CKA** (Certified Kubernetes Administrator)
- **CKAD** (Certified Kubernetes Application Developer)
- **CKS** (Certified Kubernetes Security Specialist)
- **CKNE** (Certified Kubernetes Network Engineer)
- **CNPE** (Cloud Native Platform Engineering)

## Repository Structure

```text
.
├── proxmox/    # Proxmox VE cluster provisioning (Terraform bpg/proxmox + Cloud-init)
└── .gitignore
```

## Quick Start (Proxmox)

1. Complete the one-time **Proxmox-side setup** in [proxmox/README.md](proxmox/README.md#1-proxmox-side-setup-one-time).
2. Configure your environment variables (for secrets) and non-secret `terraform.tfvars`:
   ```bash
   cd proxmox
   cp terraform.tfvars.example terraform.tfvars
   export PROXMOX_VE_API_TOKEN="terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
   ```
3. Provision a study profile:
   ```bash
   make init
   make up PROFILE=ckne       # standard | ha | cks | ckne
   make kubeconfig PROFILE=ckne
   ```

## Study Profiles

| Profile | Topology | CNI | Best For |
|---|---|---|---|
| `standard` | 1 CP + 2 Workers | Calico | CKA / CKAD / general labs |
| `ha` | 3 CP + 2 Workers + Jumpbox | Cilium | CKA HA control plane, etcd quorum & backup/restore |
| `cks` | 1 CP + 2 Workers + Jumpbox | Cilium | CKS (API server audit logging, AppArmor, Trivy) |
| `ckne` | 1 CP + 2 Workers + Jumpbox | Cilium + Hubble | CKNE / CNPE (eBPF, Hubble, Gateway API, MetalLB) |

See [proxmox/README.md](proxmox/README.md) for full documentation, manual `kubeadm` mode, soft resets, and Terraform state details.
