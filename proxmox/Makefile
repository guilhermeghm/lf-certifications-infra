PROFILE ?= standard
TFVARS  ?= terraform.tfvars
VM_USER ?= ubuntu

.PHONY: init plan up destroy kubeconfig reset fmt validate

init:
	terraform init

plan:
	terraform plan -var-file=$(TFVARS) -var-file=profiles/$(PROFILE).tfvars

up:
	terraform apply -auto-approve -var-file=$(TFVARS) -var-file=profiles/$(PROFILE).tfvars

destroy:
	terraform destroy -auto-approve -var-file=$(TFVARS) -var-file=profiles/$(PROFILE).tfvars

kubeconfig:
	@CP_IP=$$(terraform output -raw primary_cp_ip); \
	CLUSTER=$$(grep -E '^cluster_name' profiles/$(PROFILE).tfvars | awk -F'"' '{print $$2}'); \
	./scripts/fetch-kubeconfig.sh $(VM_USER)@$$CP_IP $$CLUSTER

reset:
	./scripts/reset-cluster.sh $(VM_USER)

fmt:
	terraform fmt -recursive

validate:
	terraform validate
