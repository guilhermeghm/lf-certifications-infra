locals {
  common_prep_script = templatefile("${path.module}/templates/common-prep.sh.tftpl", {
    kubernetes_version = var.kubernetes_version
    vm_user            = var.vm_user
    enable_cks_tooling = var.enable_cks_tooling
  })

  # Netplan v2 config per IP. Static addressing lives here because the VMs have
  # no Proxmox cloud-init drive.
  network_configs = {
    for ip in toset(concat(local.cp_ips, local.worker_ips, [local.jumpbox_ip])) : ip => (
      ip == "dhcp" ?
      yamlencode({
        version   = 2
        ethernets = { nic0 = { match = { name = "e*" }, dhcp4 = true } }
      }) :
      yamlencode({
        version = 2
        ethernets = {
          nic0 = {
            match       = { name = "e*" }
            dhcp4       = false
            addresses   = ["${ip}/${var.network_cidr_mask}"]
            routes      = [{ to = "default", via = var.network_gateway }]
            nameservers = { addresses = var.dns_servers }
          }
        }
      })
    )
  }
}

# The seed is delivered as a NoCloud ISO through the Proxmox API, so Terraform
# needs no SSH access to the nodes. cloud-init only applies it on first boot:
# changing user_data later requires replacing the VM.
resource "proxmox_cloudinit_bootstrap" "control_plane" {
  count = var.control_plane_count

  vm_id          = proxmox_virtual_environment_vm.control_plane[count.index].vm_id
  datastore_id   = var.iso_datastore
  network_config = local.network_configs[local.cp_ips[count.index]]

  user_data = "#cloud-config\n${yamlencode({
    hostname         = "${var.cluster_name}-cp-${count.index}"
    manage_etc_hosts = true
    package_update   = true
    packages         = ["qemu-guest-agent"]
    users = [
      {
        name                = var.vm_user
        groups              = ["sudo"]
        shell               = "/bin/bash"
        sudo                = "ALL=(ALL) NOPASSWD:ALL"
        ssh_authorized_keys = [local.ssh_public_key]
      }
    ]
    write_files = [
      {
        path        = "/usr/local/bin/common-prep.sh"
        permissions = "0755"
        content     = local.common_prep_script
      },
      {
        path        = "/usr/local/bin/node-init.sh"
        permissions = "0755"
        content = templatefile("${path.module}/templates/control-plane.sh.tftpl", {
          cp_index             = count.index
          cluster_name         = var.cluster_name
          vm_user              = var.vm_user
          bootstrap_cluster    = var.bootstrap_cluster
          primary_cp_ip        = local.primary_cp_ip
          kubeadm_token        = local.kubeadm_token
          kubeadm_cert_key     = local.kubeadm_cert_key
          pod_cidr             = var.pod_cidr
          service_cidr         = var.service_cidr
          cni                  = var.cni
          enable_cilium_hubble = var.enable_cilium_hubble
          enable_gateway_api   = var.enable_gateway_api
          enable_addons        = var.enable_addons
          enable_metallb       = var.enable_metallb
          metallb_ip_range     = var.metallb_ip_range
          enable_cks_tooling   = var.enable_cks_tooling
        })
      }
    ]
    runcmd = [
      ["systemctl", "enable", "--now", "qemu-guest-agent"],
      ["/usr/local/bin/node-init.sh"]
    ]
  })}"

  lifecycle {
    replace_triggered_by = [proxmox_virtual_environment_vm.control_plane[count.index].id]
  }
}

resource "proxmox_cloudinit_bootstrap" "worker" {
  count = var.worker_count

  vm_id          = proxmox_virtual_environment_vm.worker[count.index].vm_id
  datastore_id   = var.iso_datastore
  network_config = local.network_configs[local.worker_ips[count.index]]

  user_data = "#cloud-config\n${yamlencode({
    hostname         = "${var.cluster_name}-worker-${count.index}"
    manage_etc_hosts = true
    package_update   = true
    packages         = ["qemu-guest-agent"]
    users = [
      {
        name                = var.vm_user
        groups              = ["sudo"]
        shell               = "/bin/bash"
        sudo                = "ALL=(ALL) NOPASSWD:ALL"
        ssh_authorized_keys = [local.ssh_public_key]
      }
    ]
    write_files = [
      {
        path        = "/usr/local/bin/common-prep.sh"
        permissions = "0755"
        content     = local.common_prep_script
      },
      {
        path        = "/usr/local/bin/node-init.sh"
        permissions = "0755"
        content = templatefile("${path.module}/templates/worker.sh.tftpl", {
          bootstrap_cluster = var.bootstrap_cluster
          primary_cp_ip     = local.primary_cp_ip
          kubeadm_token     = local.kubeadm_token
        })
      }
    ]
    runcmd = [
      ["systemctl", "enable", "--now", "qemu-guest-agent"],
      ["/usr/local/bin/node-init.sh"]
    ]
  })}"

  lifecycle {
    replace_triggered_by = [proxmox_virtual_environment_vm.worker[count.index].id]
  }
}

resource "proxmox_cloudinit_bootstrap" "jumpbox" {
  count = var.create_jumpbox ? 1 : 0

  vm_id          = proxmox_virtual_environment_vm.jumpbox[0].vm_id
  datastore_id   = var.iso_datastore
  network_config = local.network_configs[local.jumpbox_ip]

  user_data = "#cloud-config\n${yamlencode({
    hostname         = "${var.cluster_name}-jumpbox"
    manage_etc_hosts = true
    package_update   = true
    packages         = ["qemu-guest-agent"]
    users = [
      {
        name                = var.vm_user
        groups              = ["sudo"]
        shell               = "/bin/bash"
        sudo                = "ALL=(ALL) NOPASSWD:ALL"
        ssh_authorized_keys = [local.ssh_public_key]
      }
    ]
    write_files = [
      {
        path        = "/usr/local/bin/node-init.sh"
        permissions = "0755"
        content = templatefile("${path.module}/templates/jumpbox.sh.tftpl", {
          kubernetes_version = var.kubernetes_version
          vm_user            = var.vm_user
        })
      }
    ]
    runcmd = [
      ["systemctl", "enable", "--now", "qemu-guest-agent"],
      ["/usr/local/bin/node-init.sh"]
    ]
  })}"

  lifecycle {
    replace_triggered_by = [proxmox_virtual_environment_vm.jumpbox[0].id]
  }
}
