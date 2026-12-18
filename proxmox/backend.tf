# By default, Terraform stores state locally in `proxmox/terraform.tfstate` (gitignored).
# Note: Terraform state contains sensitive values (e.g. kubeadm bootstrap tokens).
#
# To use a remote S3-compatible backend (e.g. MinIO, Garage, Cloudflare R2, or AWS S3),
# uncomment and configure the block below, then run `terraform init -migrate-state`.

# terraform {
#   backend "s3" {
#     bucket                      = "homelab-terraform-state"
#     key                         = "lf-certifications/proxmox/terraform.tfstate"
#     region                      = "us-east-1"
#     endpoints                   = { s3 = "https://minio.homelab.local:9000" }
#     skip_credentials_validation = true
#     skip_metadata_api_check     = true
#     skip_region_validation      = true
#     use_path_style              = true
#   }
# }
