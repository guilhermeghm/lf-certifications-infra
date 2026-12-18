terraform {
  required_version = ">= 1.5.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.66.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  username  = var.proxmox_username
  password  = var.proxmox_password
  insecure  = var.proxmox_insecure

  ssh {
    agent    = true
    username = var.proxmox_ssh_username
  }
}

# Deterministic kubeadm bootstrap token (<6-char>.<16-char>) so nodes can join
# autonomously via cloud-init without external orchestration.
resource "random_string" "kubeadm_token_id" {
  length  = 6
  special = false
  upper   = false
}

resource "random_string" "kubeadm_token_secret" {
  length  = 16
  special = false
  upper   = false
}

# Certificate key for HA control-plane joins (64 hex chars).
resource "random_id" "kubeadm_cert_key" {
  byte_length = 32
}

locals {
  kubeadm_token    = "${random_string.kubeadm_token_id.result}.${random_string.kubeadm_token_secret.result}"
  kubeadm_cert_key = random_id.kubeadm_cert_key.hex

  # Read SSH public key from file path if provided, otherwise use inline key.
  ssh_public_key = var.ssh_public_key != "" ? trimspace(var.ssh_public_key) : trimspace(file(pathexpand(var.ssh_public_key_path)))

  # Static IP calculation:
  # cp-0 .. cp-(n-1)     => base_ip_last_octet + 0 ..
  # worker-0 .. worker-n => base_ip_last_octet + 10 ..
  # jumpbox              => base_ip_last_octet + 50
  cp_ips = [
    for i in range(var.control_plane_count) :
    var.use_dhcp ? "dhcp" : "${var.network_ip_prefix}.${var.network_ip_start + i}"
  ]

  worker_ips = [
    for i in range(var.worker_count) :
    var.use_dhcp ? "dhcp" : "${var.network_ip_prefix}.${var.network_ip_start + 10 + i}"
  ]

  jumpbox_ip = var.use_dhcp ? "dhcp" : "${var.network_ip_prefix}.${var.network_ip_start + 19}"

  primary_cp_ip = local.cp_ips[0]
  vm_datastores = length(var.vm_datastores) > 0 ? var.vm_datastores : [var.vm_datastore]
}
