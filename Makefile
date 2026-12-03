# Shortcuts. Run `make help` to see them all.
# Use a different folder with:  make plan DIR=s3-static-website
DIR ?= infra
TF  := terraform -chdir=$(DIR)

.PHONY: help init plan apply destroy output fmt validate test run

help:            ## Show this help
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

init:            ## Download providers (run once)
	$(TF) init

plan: init       ## Preview what will be created/changed
	$(TF) plan

apply: init      ## Create/update the AWS resources
	$(TF) apply

destroy:         ## Delete everything (stop paying!)
	$(TF) destroy

output:          ## Show outputs (URL, IDs)
	$(TF) output

fmt:             ## Auto-format all Terraform files
	terraform fmt -recursive

validate:        ## Check both Terraform projects for errors
	terraform -chdir=infra init -backend=false -input=false >/dev/null && terraform -chdir=infra validate
	terraform -chdir=s3-static-website init -backend=false -input=false >/dev/null && terraform -chdir=s3-static-website validate

test:            ## Run the Flask app tests
	cd app && python3 -m pytest -q

run:             ## Run the Flask app locally on http://localhost:5000
	cd app && python3 app.py
