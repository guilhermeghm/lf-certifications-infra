resource "proxmox_virtual_environment_vm" "control_plane" {
  count = var.control_plane_count

  name        = "${var.cluster_name}-cp-${count.index}"
  description = "Kubernetes control plane node (${var.cluster_name})"
  tags        = ["k8s", "control-plane", var.cluster_name]
  node_name   = element(var.proxmox_nodes, count.index)
  vm_id       = var.vm_id_start + count.index

  agent {
    enabled = true
  }

  # proxmox_cloudinit_bootstrap attaches the seed and starts the VM.
  started         = false
  stop_on_destroy = true

  cdrom {
    interface = "ide0"
    file_id   = "none"
  }

  cpu {
    cores = var.cp_cores
    type  = "host"
  }

  memory {
    dedicated = var.cp_memory_mb
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = lookup(var.node_datastores, element(var.proxmox_nodes, count.index), element(local.vm_datastores, count.index))
    import_from  = proxmox_download_file.ubuntu_cloud_image[var.shared_iso_storage ? var.proxmox_nodes[0] : element(var.proxmox_nodes, count.index)].id
    interface    = "scsi0"
    iothread     = true
    discard      = "on"
    ssd          = true
    size         = var.cp_disk_gb
  }

  network_device {
    bridge  = var.network_bridge
    vlan_id = var.vlan_id
  }

  lifecycle {
    ignore_changes = [started]
  }
}

resource "proxmox_virtual_environment_vm" "worker" {
  count = var.worker_count

  name        = "${var.cluster_name}-worker-${count.index}"
  description = "Kubernetes worker node (${var.cluster_name})"
  tags        = ["k8s", "worker", var.cluster_name]
  node_name   = element(var.proxmox_nodes, count.index + var.control_plane_count)
  vm_id       = var.vm_id_start + 10 + count.index

  agent {
    enabled = true
  }

  started         = false
  stop_on_destroy = true

  cdrom {
    interface = "ide0"
    file_id   = "none"
  }

  cpu {
    cores = var.worker_cores
    type  = "host"
  }

  memory {
    dedicated = var.worker_memory_mb
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = lookup(var.node_datastores, element(var.proxmox_nodes, count.index + var.control_plane_count), element(local.vm_datastores, count.index + var.control_plane_count))
    import_from  = proxmox_download_file.ubuntu_cloud_image[var.shared_iso_storage ? var.proxmox_nodes[0] : element(var.proxmox_nodes, count.index + var.control_plane_count)].id
    interface    = "scsi0"
    iothread     = true
    discard      = "on"
    ssd          = true
    size         = var.worker_disk_gb
  }

  network_device {
    bridge  = var.network_bridge
    vlan_id = var.vlan_id
  }

  lifecycle {
    ignore_changes = [started]
  }

  depends_on = [proxmox_virtual_environment_vm.control_plane]
}

resource "proxmox_virtual_environment_vm" "jumpbox" {
  count = var.create_jumpbox ? 1 : 0

  name        = "${var.cluster_name}-jumpbox"
  description = "Kubernetes exam workstation / jumpbox (${var.cluster_name})"
  tags        = ["k8s", "jumpbox", var.cluster_name]
  node_name   = element(var.proxmox_nodes, 0)
  vm_id       = var.vm_id_start + 19

  agent {
    enabled = true
  }

  started         = false
  stop_on_destroy = true

  cdrom {
    interface = "ide0"
    file_id   = "none"
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 2048
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = lookup(var.node_datastores, element(var.proxmox_nodes, 0), element(local.vm_datastores, 0))
    import_from  = proxmox_download_file.ubuntu_cloud_image[var.proxmox_nodes[0]].id
    interface    = "scsi0"
    iothread     = true
    discard      = "on"
    ssd          = true
    size         = 20
  }

  network_device {
    bridge  = var.network_bridge
    vlan_id = var.vlan_id
  }

  lifecycle {
    ignore_changes = [started]
  }
}
