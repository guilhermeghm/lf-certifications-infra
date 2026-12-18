output "control_planes" {
  description = "Control plane nodes and their IP addresses"
  value = {
    for idx, vm in proxmox_virtual_environment_vm.control_plane :
    vm.name => {
      node = vm.node_name
      vmid = vm.vm_id
      ip   = var.use_dhcp ? try(vm.ipv4_addresses[1][0], "pending-dhcp") : local.cp_ips[idx]
    }
  }
}

output "workers" {
  description = "Worker nodes and their IP addresses"
  value = {
    for idx, vm in proxmox_virtual_environment_vm.worker :
    vm.name => {
      node = vm.node_name
      vmid = vm.vm_id
      ip   = var.use_dhcp ? try(vm.ipv4_addresses[1][0], "pending-dhcp") : local.worker_ips[idx]
    }
  }
}

output "jumpbox" {
  description = "Jumpbox / workstation VM (if enabled)"
  value = var.create_jumpbox ? {
    name = proxmox_virtual_environment_vm.jumpbox[0].name
    node = proxmox_virtual_environment_vm.jumpbox[0].node_name
    vmid = proxmox_virtual_environment_vm.jumpbox[0].vm_id
    ip   = var.use_dhcp ? try(proxmox_virtual_environment_vm.jumpbox[0].ipv4_addresses[1][0], "pending-dhcp") : local.jumpbox_ip
  } : null
}

output "primary_cp_ip" {
  description = "IP address of the primary control plane (cp-0)"
  value       = var.use_dhcp ? try(proxmox_virtual_environment_vm.control_plane[0].ipv4_addresses[1][0], "pending-dhcp") : local.primary_cp_ip
}

output "ssh_primary_cp" {
  description = "SSH command for the primary control plane"
  value       = "ssh ${var.vm_user}@${var.use_dhcp ? try(proxmox_virtual_environment_vm.control_plane[0].ipv4_addresses[1][0], "<cp-0-ip>") : local.primary_cp_ip}"
}

output "fetch_kubeconfig_command" {
  description = "Command to fetch kubeconfig to your local machine"
  value       = "./scripts/fetch-kubeconfig.sh ${var.vm_user}@${var.use_dhcp ? try(proxmox_virtual_environment_vm.control_plane[0].ipv4_addresses[1][0], "<cp-0-ip>") : local.primary_cp_ip} ${var.cluster_name}"
}
