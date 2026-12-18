# HA 3 Control Planes + 2 Workers (CKA HA / etcd quorum / backup & restore)
cluster_name        = "k8s-ha"
control_plane_count = 3
worker_count        = 2
create_jumpbox      = true
bootstrap_cluster   = true
cni                 = "cilium"
enable_gateway_api  = true
enable_addons       = true
enable_cks_tooling  = false
enable_metallb      = false
