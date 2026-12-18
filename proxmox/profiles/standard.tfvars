# Standard 1 Control Plane + 2 Workers (CKA / CKAD)
cluster_name        = "k8s-standard"
control_plane_count = 1
worker_count        = 2
create_jumpbox      = false
bootstrap_cluster   = true
cni                 = "calico"
enable_gateway_api  = true
enable_addons       = true
enable_cks_tooling  = false
enable_metallb      = false
