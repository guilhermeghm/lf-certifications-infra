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
   export PROXMOX_VE_API_TOKEN='terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'
   ```
3. Provision a study profile:
   ```bash
   make init
   make up PROFILE=ckne       # cka | ckad | cks | ckne | cnpe
   make kubeconfig PROFILE=ckne
   ```

## Study Profiles

Defaults to **Kubernetes v1.37** (matching the current Linux Foundation CKA/CKAD/CKS exam environment). Each profile uses its own Terraform workspace and non-overlapping VMIDs/IPs so you can run **multiple clusters simultaneously**:

| Profile | VMIDs | VM IPs (`172.16.1.x`) | Topology | CNI | Highlights |
|---|---|---|---|---|---|
| `cka` | `500–519` | `.100–.119` | 1 CP + 2 Workers | Calico | Cluster admin, Gateway API, metrics-server, local-path storage |
| `ckad` | `520–539` | `.120–.139` | 1 CP + 2 Workers | Calico | Fast app dev, workloads, NetworkPolicies, Gateway API |
| `cks` | `540–559` | `.140–.159` | 1 CP + 2 Workers + Jumpbox | Cilium | API server audit logging, AppArmor, Trivy |
| `ckne` | `560–579` | `.160–.179` | 1 CP + 2 Workers + Jumpbox | Cilium + Hubble | eBPF, Hubble observability, Gateway API, MetalLB (`.230–.239`) |
| `cnpe` | `580–599` | `.180–.199` | 1 CP + 2 Workers + Jumpbox | Cilium + Hubble | Platform engineering, Gateway API, MetalLB (`.240–.249`) |

Override any sizing or topology option via `EXTRA_ARGS`:
```bash
make up PROFILE=cka EXTRA_ARGS="-var='control_plane_count=3' -var='worker_count=3'"
```

See [proxmox/README.md](proxmox/README.md) for full documentation, manual `kubeadm` mode, soft resets, and Terraform state details.
