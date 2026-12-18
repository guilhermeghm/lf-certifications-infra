# CKAD (Certified Kubernetes Application Developer)
cluster_name        = "k8s-ckad"
vm_id_start         = 520
network_ip_start    = 120
control_plane_count = 1
worker_count        = 2
create_jumpbox      = false
bootstrap_cluster   = true
cni                 = "calico"
enable_gateway_api  = true
enable_addons       = true
enable_cks_tooling  = false
enable_metallb      = false
