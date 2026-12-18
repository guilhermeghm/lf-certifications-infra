# CKS Security-Hardened Profile (Audit logging, AppArmor, Trivy, Cilium)
cluster_name        = "k8s-cks"
vm_id_start         = 540
network_ip_start    = 140
control_plane_count = 1
worker_count        = 2
create_jumpbox      = true
bootstrap_cluster   = true
cni                 = "cilium"
enable_gateway_api  = false
enable_addons       = true
enable_cks_tooling  = true
enable_metallb      = false
