# =============================================================================
# Proxmox Connection & Cluster Placement
# =============================================================================
variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint URL (e.g., https://pve.homelab.local:8006/)"
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox API token (e.g., terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx). Leave null if using username/password."
  type        = string
  default     = null
  sensitive   = true
}

variable "proxmox_username" {
  description = "Proxmox username (only needed if proxmox_api_token is null)"
  type        = string
  default     = null
}

variable "proxmox_password" {
  description = "Proxmox password (only needed if proxmox_api_token is null)"
  type        = string
  default     = null
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Skip TLS verification for self-signed Proxmox certificates"
  type        = bool
  default     = true
}

variable "proxmox_ssh_username" {
  description = "SSH username on Proxmox host (used by bpg/proxmox for snippet uploads)"
  type        = string
  default     = "root"
}

variable "proxmox_nodes" {
  description = "List of Proxmox cluster node names to distribute VMs across round-robin"
  type        = list(string)
  default     = ["server1", "server2", "server3"]
}

variable "vm_datastore" {
  description = "Default Proxmox datastore for VM disks when vm_datastores is empty (e.g., disk1, local-lvm)"
  type        = string
  default     = "disk1"
}

variable "vm_datastores" {
  description = "Optional list of Proxmox datastores to distribute VM disks across round-robin (overrides vm_datastore if non-empty)"
  type        = list(string)
  default     = []
}

variable "node_datastores" {
  description = "Optional map of Proxmox node name -> datastore ID for node-local disks (e.g., { server1 = \"ssd1\", server2 = \"local-lvm\" })."
  type        = map(string)
  default     = {}
}

variable "iso_datastore" {
  description = "Proxmox datastore for downloaded cloud images (must support 'iso' or 'import' content)"
  type        = string
  default     = "disk1"
}

variable "snippets_datastore" {
  description = "Proxmox datastore for cloud-init snippets (must have 'snippets' content enabled)"
  type        = string
  default     = "disk1"
}

variable "shared_iso_storage" {
  description = "Set true if iso_datastore is shared across all proxmox_nodes (e.g., NFS/CephFS); false downloads once per node"
  type        = bool
  default     = true
}

# =============================================================================
# VM Image & Access
# =============================================================================
variable "ubuntu_cloud_image_url" {
  description = "Ubuntu cloud image URL (defaults to Ubuntu 24.04 LTS Noble)"
  type        = string
  default     = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}

variable "vm_user" {
  description = "Default Linux user created via cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Inline SSH public key. If empty, ssh_public_key_path is read instead."
  type        = string
  default     = ""
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key file"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

# =============================================================================
# Network Configuration
# =============================================================================
variable "network_bridge" {
  description = "Proxmox network bridge (e.g., vmbr0)"
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  description = "Optional VLAN tag for VM NICs (null for untagged)"
  type        = number
  default     = null
}

variable "use_dhcp" {
  description = "Use DHCP instead of static IPs. Static IPs are recommended for predictable multi-node kubeadm."
  type        = bool
  default     = false
}

variable "network_ip_prefix" {
  description = "First 3 octets of the subnet for static IPs (e.g., 192.168.1)"
  type        = string
  default     = "172.16.1"
}

variable "network_ip_start" {
  description = "Starting last octet: CPs start at +0, workers at +10, jumpbox at +50"
  type        = number
  default     = 150
}

variable "network_cidr_mask" {
  description = "Subnet mask bit length (e.g., 24)"
  type        = number
  default     = 24
}

variable "network_gateway" {
  description = "Default gateway IP for static IP mode"
  type        = string
  default     = "172.16.1.1"
}

variable "dns_servers" {
  description = "DNS servers configured on VMs"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

# =============================================================================
# Cluster Topology & Sizing
# =============================================================================
variable "cluster_name" {
  description = "Prefix for VM names and Kubernetes cluster name"
  type        = string
  default     = "k8s-lab"
}

variable "vm_id_start" {
  description = "Starting Proxmox VMID (CPs: +0.., Workers: +10.., Jumpbox: +50)"
  type        = number
  default     = 500
}

variable "control_plane_count" {
  description = "Number of control plane nodes (1 for standard, 3 for HA)"
  type        = number
  default     = 1

  validation {
    condition     = var.control_plane_count >= 1 && var.control_plane_count % 2 == 1
    error_message = "control_plane_count must be an odd number >= 1 (e.g., 1 or 3)."
  }
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}

variable "create_jumpbox" {
  description = "Create a dedicated workstation/jumpbox VM with CLI tools (kubectl, helm, k9s, cilium, etcdctl, trivy)"
  type        = bool
  default     = false
}

variable "cp_cores" {
  type    = number
  default = 2
}

variable "cp_memory_mb" {
  type    = number
  default = 4096
}

variable "cp_disk_gb" {
  type    = number
  default = 32
}

variable "worker_cores" {
  type    = number
  default = 2
}

variable "worker_memory_mb" {
  type    = number
  default = 4096
}

variable "worker_disk_gb" {
  type    = number
  default = 40
}

# =============================================================================
# Kubernetes & Exam Feature Toggles (CKA / CKAD / CKS / CKNE / CNPE)
# =============================================================================
variable "kubernetes_version" {
  description = "Kubernetes minor.patch version to install from pkgs.k8s.io (e.g., 1.32)"
  type        = string
  default     = "1.37"
}

variable "bootstrap_cluster" {
  description = "If true, automatically runs kubeadm init/join and installs CNI/addons. Set false to practice manual kubeadm setup."
  type        = bool
  default     = true
}

variable "cni" {
  description = "CNI plugin to install: 'cilium', 'calico', or 'none' (install manually later)"
  type        = string
  default     = "cilium"

  validation {
    condition     = contains(["cilium", "calico", "none"], var.cni)
    error_message = "cni must be one of: 'cilium', 'calico', 'none'."
  }
}

variable "pod_cidr" {
  description = "Pod network CIDR"
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "Service network CIDR"
  type        = string
  default     = "10.96.0.0/12"
}

variable "enable_cilium_hubble" {
  description = "Enable Cilium Hubble observability & CLI (great for CKNE)"
  type        = bool
  default     = true
}

variable "enable_gateway_api" {
  description = "Install Kubernetes Gateway API CRDs (great for CKA & CKNE)"
  type        = bool
  default     = true
}

variable "enable_metallb" {
  description = "Install MetalLB for LoadBalancer Services in homelab (great for CKNE & CNPE)"
  type        = bool
  default     = false
}

variable "metallb_ip_range" {
  description = "IP range for MetalLB L2 pool (e.g., 192.168.1.240-192.168.1.250)"
  type        = string
  default     = "172.16.1.240-172.16.1.250"
}

variable "enable_addons" {
  description = "Install metrics-server, local-path-provisioner, and helm"
  type        = bool
  default     = true
}

variable "enable_cks_tooling" {
  description = "Enable kube-apiserver audit logging and install CKS tools (trivy, kube-bench, apparmor-utils, etcd-client)"
  type        = bool
  default     = false
}
