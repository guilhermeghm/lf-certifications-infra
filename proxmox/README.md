# Proxmox Kubernetes Certification Homelab

Provision reproducible multi-node Kubernetes clusters on a **Proxmox VE cluster** using **Terraform (`bpg/proxmox`)** and **Cloud-init** (no Ansible required).

---

## 1. Local Machine Setup (macOS / Linux)

Install the required CLI tools on your local workstation (not on Proxmox):

```bash
# macOS (Homebrew)
brew install terraform jq kubernetes-cli
```

Ensure you have an SSH keypair. Terraform only uses its public key, which cloud-init installs in the VMs so you can log in. Terraform itself needs no SSH access to the Proxmox nodes.

```bash
# Only if you don't already have an SSH key
ssh-keygen -t ed25519 -C "homelab"
```

---

## 2. Proxmox-Side Setup (One-Time, From Scratch)

You can do this completely via the **Proxmox Web UI** (no local Proxmox CLI needed), or using the **Shell** tab built into the Proxmox Web UI (`pveum` and `pvesm` are already installed on every Proxmox node).

### A. Create a Terraform Role, User & API Token

#### Option 1: Proxmox Web UI (Click-by-Click)
1. **Create Role**: Go to **Datacenter → Permissions → Roles → Create**:
   - **Name**: `TerraformProv`
   - **Privileges**: Select:
     `Datastore.Allocate`, `Datastore.AllocateSpace`, `Datastore.AllocateTemplate`, `Datastore.Audit`, `Pool.Allocate`, `SDN.Use`, `Sys.Audit`, `Sys.Console`, `Sys.Modify`, `VM.Allocate`, `VM.Audit`, `VM.Clone`, `VM.Config.CDROM`, `VM.Config.Cloudinit`, `VM.Config.CPU`, `VM.Config.Disk`, `VM.Config.HWType`, `VM.Config.Memory`, `VM.Config.Network`, `VM.Config.Options`, `VM.GuestAgent.Audit`, `VM.Migrate`, `VM.PowerMgmt`
2. **Create User**: Go to **Datacenter → Permissions → Users → Add**:
   - **User name**: `terraform`
   - **Realm**: `Proxmox VE authentication server` (`pve`)
3. **Assign Permissions**: Go to **Datacenter → Permissions → Add → User Permission**:
   - **Path**: `/`
   - **User**: `terraform@pve`
   - **Role**: `TerraformProv`
4. **Create API Token**: Go to **Datacenter → Permissions → API Tokens → Add**:
   - **User**: `terraform@pve`
   - **Token ID**: `provider`
   - **Privilege Separation**: **Unchecked** (`privsep=0`)
   - Click **Add** and **copy the Token Secret immediately** (it is only shown once).

#### Option 2: Proxmox Web UI → Node → Shell
Open any node in the Proxmox Web UI, click **Shell** (top-right), and run:

```bash
pveum role add TerraformProv -privs "Datastore.Allocate Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Pool.Allocate Sys.Audit Sys.Console Sys.Modify SDN.Use VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.GuestAgent.Audit VM.Migrate VM.PowerMgmt"
pveum user add terraform@pve
pveum aclmod / -user terraform@pve -role TerraformProv
pveum user token add terraform@pve provider --privsep=0
```

### B. Enable `ISO` and `Import` Content on Storage
Terraform downloads the Ubuntu cloud image into **Import** storage and delivers each VM's cloud-init seed as a temporary **ISO**, both through the API:

- **Web UI**: Go to **Datacenter → Storage → `local` → Edit → Content** and make sure **Disk image**, **ISO image**, and **Import** are selected.
- **Or in Proxmox Node Shell**:
  ```bash
  pvesm set disk1 --content images,iso,import
  ```

*(If `local` is not shared across your Proxmox cluster nodes, keep `shared_iso_storage = false` in `terraform.tfvars` so Terraform downloads the image to each node in `proxmox_nodes`.)*

### C. Token Privileges for Cloud-Init
`proxmox_cloudinit_bootstrap` attaches the seed ISO, starts the VM, and reads cloud-init's result through the QEMU guest agent. Besides the usual VM and datastore privileges, the token's role needs `Datastore.AllocateTemplate` (ISO upload), `VM.Config.CDROM` and `VM.GuestAgent.FileRead`:

```bash
pveum role modify TerraformProv --append 1 --privs VM.GuestAgent.FileRead
```

cloud-init applies the seed on a VM's first boot only. Changing the user data later means replacing the VM (`make up` after `make destroy`).

---

## 3. Secrets & Configuration

Never commit secrets to Git. Keep `terraform.tfvars` (which is gitignored) for non-secret settings and pass credentials via **environment variables**:

```bash
cd proxmox
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your endpoint, proxmox_nodes, datastores, and subnet

# Set your API token in the environment (or inject via 1Password / Bitwarden / direnv)
export PROXMOX_VE_API_TOKEN='terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'
```

*(Alternatively, `export TF_VAR_proxmox_api_token="..."` also works.)*

---

## 4. Usage

```bash
make init
make up PROFILE=ckne       # cka | ckad | cks | ckne | cnpe
make kubeconfig PROFILE=ckne
export KUBECONFIG=~/.kube/config-k8s-ckne
kubectl get nodes -o wide
```

### Running Multiple Profiles Simultaneously
Each `make` target automatically selects a dedicated Terraform workspace (`terraform workspace select -or-create <PROFILE>`), and each profile in `profiles/*.tfvars` uses non-overlapping `vm_id_start`, `network_ip_start`, and `metallb_ip_range` values—so you can run `cka`, `cks`, `ckne`, etc. side-by-side without conflicts. Each profile also exports its kubeconfig to a separate file (`~/.kube/config-k8s-<profile>`), so fetching one profile never overwrites another.

### Extra Parameters (HA, More Nodes, Custom K8s Version)
Pass any Terraform variable override via `EXTRA_ARGS`:
```bash
# HA control plane (3 CPs) + 3 workers
make up PROFILE=cka EXTRA_ARGS="-var='control_plane_count=3' -var='worker_count=3'"

# Specific Kubernetes version for upgrade practice
make up PROFILE=cka EXTRA_ARGS="-var='kubernetes_version=1.36'"
```

### Multiple or Node-Local Datastores
By default, all VM disks use `vm_datastore` (e.g., `"disk1"`). To spread VMs across multiple datastores or use a disk that only exists on one Proxmox host:
```hcl
# Option A: Round-robin across multiple datastores
vm_datastores = ["disk1", "local-lvm"]

# Option B: Map specific Proxmox hosts to their own local disk
node_datastores = {
  server1 = "local-lvm"
  server2 = "disk1"
  server3 = "disk1"
}
```
Or pin a single profile to one host and disk via `EXTRA_ARGS`:
```bash
make up PROFILE=cnpe EXTRA_ARGS="-var='proxmox_nodes=["server1"]' -var='vm_datastore=local-lvm'"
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

## 5. Terraform State

- **Default (Local)**: State is stored locally in `proxmox/terraform.tfstate` (already in `.gitignore`).
  > **Note**: `terraform.tfstate` contains sensitive values in plaintext (such as the generated `kubeadm` bootstrap token). Do not commit or share it.
- **Remote (Optional)**: If you work from multiple machines or want centralized state, see [backend.tf](backend.tf) for a ready-to-use S3-compatible remote backend template (MinIO / Garage / R2 / AWS S3).
