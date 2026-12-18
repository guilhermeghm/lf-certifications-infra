PROFILE    ?= cka
TFVARS     ?= terraform.tfvars
VM_USER    ?= ubuntu
EXTRA_ARGS ?=

.PHONY: init workspace plan up destroy kubeconfig reset fmt validate

init:
	terraform init

workspace:
	@terraform workspace select -or-create $(PROFILE) >/dev/null

plan: workspace
	terraform plan -var-file=$(TFVARS) -var-file=profiles/$(PROFILE).tfvars $(EXTRA_ARGS)

up: workspace
	terraform apply -auto-approve -var-file=$(TFVARS) -var-file=profiles/$(PROFILE).tfvars $(EXTRA_ARGS)

destroy: workspace
	terraform destroy -auto-approve -var-file=$(TFVARS) -var-file=profiles/$(PROFILE).tfvars $(EXTRA_ARGS)

kubeconfig: workspace
	@CP_IP=$$(terraform output -raw primary_cp_ip); \
	CLUSTER=$$(grep -E '^cluster_name' profiles/$(PROFILE).tfvars | awk -F'"' '{print $$2}'); \
	./scripts/fetch-kubeconfig.sh $(VM_USER)@$$CP_IP $$CLUSTER

reset: workspace
	./scripts/reset-cluster.sh $(VM_USER)

fmt:
	terraform fmt -recursive

validate:
	terraform validate
