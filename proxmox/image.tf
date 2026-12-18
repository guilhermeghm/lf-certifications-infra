# Download the Ubuntu cloud image once (if shared_iso_storage = true)
# or once per Proxmox cluster node (if using local storage).
locals {
  image_download_nodes = var.shared_iso_storage ? toset([var.proxmox_nodes[0]]) : toset(var.proxmox_nodes)
}

resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  for_each = local.image_download_nodes

  content_type = "iso"
  datastore_id = var.iso_datastore
  node_name    = each.value
  url          = var.ubuntu_cloud_image_url
  file_name    = "${var.cluster_name}-ubuntu-24.04-cloudimg-amd64.img"
  overwrite    = false
}
