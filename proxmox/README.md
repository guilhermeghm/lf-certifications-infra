# Proxmox Kubernetes Certification Homelab

Provision reproducible multi-node Kubernetes clusters on a **Proxmox VE cluster** using **Terraform (`bpg/proxmox`)** and **Cloud-init** (no Ansible required).

---

## 1. Proxmox-Side Setup (One-Time)

Run these steps once on your Proxmox VE cluster before running Terraform.

### A. Create a Terraform Role, User & API Token
SSH into any Proxmox node (as `root`) and run:

```bash
# 1. Create a role with the permissions needed by bpg/proxmox
pveum role add TerraformProv -privs "Datastore.Allocate Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Pool.Allocate Sys.Audit Sys.Console Sys.Modify SDN.Use VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Migrate VM.Monitor VM.PowerMgmt"

# 2. Create the user and assign the role
pveum user add terraform@pve
pveum aclmod / -user terraform@pve -role TerraformProv

# 3. Generate an API token (copy the secret value shown once!)
pveum user token add terraform@pve provider --privsep=0
```

### B. Enable `Snippets` and `ISO` Content on Storage
`bpg/proxmox` uploads cloud-init files as **snippets** and downloads the Ubuntu cloud image as an **ISO**:

- **CLI** (on Proxmox):
  ```bash
  pvesm set local --content iso,vztmpl,backup,snippets
  ```
- **Web UI**: **Datacenter → Storage → `local` → Edit → Content** → select **ISO image** and **Snippets**.

*(If your `local` storage is not shared across nodes, keep `shared_iso_storage = false` in `terraform.tfvars` so Terraform downloads the image to each node in `proxmox_nodes`.)*

### C. Configure SSH Agent Access to Proxmox
`bpg/proxmox` uses SSH (via your local `ssh-agent`) to upload cloud-init snippets:

```bash
ssh-copy-id root@pve1.homelab.local
ssh-add ~/.ssh/id_ed25519
```

---

## 2. Secrets & Configuration

Never commit secrets to Git. Keep `terraform.tfvars` (which is gitignored) for non-secret settings and pass credentials via **environment variables**:

```bash
cd proxmox
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your endpoint, proxmox_nodes, datastores, and subnet

# Set your API token in the environment (or inject via 1Password / Bitwarden / direnv)
export PROXMOX_VE_API_TOKEN="terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
```

*(Alternatively, `export TF_VAR_proxmox_api_token="..."` also works.)*

---

## 3. Usage

```bash
make init
make up PROFILE=ckne       # standard | ha | cks | ckne
make kubeconfig PROFILE=ckne
export KUBECONFIG=~/.kube/config-k8s-ckne
kubectl get nodes -o wide
```

### Recreation & Manual Practice
- **Full recreation (clean VMs in ~2–3 min)**:
  ```bash
  make destroy PROFILE=ckne && make up PROFILE=ckne
  ```
- **Soft reset (wipe Kubernetes only, keep VMs)**:
  ```bash
  make reset
  ```
- **Manual `kubeadm` practice**: Set `bootstrap_cluster = false` (or `cni = "none"`) in your `.tfvars` to provision VMs with `containerd` and `kubeadm`/`kubelet`/`kubectl` ready for manual `kubeadm init` / `kubeadm join`.

---

## 4. Terraform State

- **Default (Local)**: State is stored locally in `proxmox/terraform.tfstate` (already in `.gitignore`).
  > **Note**: `terraform.tfstate` contains sensitive values in plaintext (such as the generated `kubeadm` bootstrap token). Do not commit or share it.
- **Remote (Optional)**: If you work from multiple machines or want centralized state, see [backend.tf](backend.tf) for a ready-to-use S3-compatible remote backend template (MinIO / Garage / R2 / AWS S3).
