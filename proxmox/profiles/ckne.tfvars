# CKNE / CNPE Networking Profile (Cilium + Hubble + Gateway API + MetalLB)
cluster_name         = "k8s-ckne"
vm_id_start          = 560
network_ip_start     = 160
control_plane_count  = 1
worker_count         = 2
create_jumpbox       = true
bootstrap_cluster    = true
cni                  = "cilium"
enable_cilium_hubble = true
enable_gateway_api   = true
enable_addons        = true
enable_metallb       = true
metallb_ip_range     = "172.16.1.230-172.16.1.239"
enable_cks_tooling   = false
