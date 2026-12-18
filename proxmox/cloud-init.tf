locals {
  common_prep_script = templatefile("${path.module}/templates/common-prep.sh.tftpl", {
    kubernetes_version = var.kubernetes_version
    vm_user            = var.vm_user
    enable_cks_tooling = var.enable_cks_tooling
  })
}

resource "proxmox_virtual_environment_file" "cp_cloud_init" {
  count = var.control_plane_count

  content_type = "snippets"
  datastore_id = var.snippets_datastore
  node_name    = element(var.proxmox_nodes, count.index)

  source_raw {
    file_name = "${var.cluster_name}-cp-${count.index}-cloud-init.yaml"
    data = "#cloud-config\n${yamlencode({
      hostname         = "${var.cluster_name}-cp-${count.index}"
      manage_etc_hosts = true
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
        ["/usr/local/bin/node-init.sh"]
      ]
    })}"
  }
}

resource "proxmox_virtual_environment_file" "worker_cloud_init" {
  count = var.worker_count

  content_type = "snippets"
  datastore_id = var.snippets_datastore
  node_name    = element(var.proxmox_nodes, count.index + var.control_plane_count)

  source_raw {
    file_name = "${var.cluster_name}-worker-${count.index}-cloud-init.yaml"
    data = "#cloud-config\n${yamlencode({
      hostname         = "${var.cluster_name}-worker-${count.index}"
      manage_etc_hosts = true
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
        ["/usr/local/bin/node-init.sh"]
      ]
    })}"
  }
}

resource "proxmox_virtual_environment_file" "jumpbox_cloud_init" {
  count = var.create_jumpbox ? 1 : 0

  content_type = "snippets"
  datastore_id = var.snippets_datastore
  node_name    = element(var.proxmox_nodes, 0)

  source_raw {
    file_name = "${var.cluster_name}-jumpbox-cloud-init.yaml"
    data = "#cloud-config\n${yamlencode({
      hostname         = "${var.cluster_name}-jumpbox"
      manage_etc_hosts = true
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
        ["/usr/local/bin/node-init.sh"]
      ]
    })}"
  }
}
