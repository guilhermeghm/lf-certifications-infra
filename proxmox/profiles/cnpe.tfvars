# CNPE (Cloud Native Platform Engineering)
cluster_name         = "k8s-cnpe"
vm_id_start          = 580
network_ip_start     = 180
control_plane_count  = 1
worker_count         = 2
create_jumpbox       = true
bootstrap_cluster    = true
cni                  = "cilium"
enable_cilium_hubble = true
enable_gateway_api   = true
enable_addons        = true
enable_metallb       = true
metallb_ip_range     = "172.16.1.240-172.16.1.249"
enable_cks_tooling   = false
