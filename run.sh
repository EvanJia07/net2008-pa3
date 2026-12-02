#!/usr/bin/env bash

set -euo pipefail

# Move to the project folder
cd "$(dirname "$0")"

# Destroy infrastructure if requested
if [[ "${1:-}" == "destroy" ]]; then
    terraform -chdir=infra destroy -auto-approve
    exit 0
fi

# Create evidence folder
mkdir -p evidence

# Build Docker image
echo "Building Docker image..."
docker build -t net2008-pa3:1.0 ./app

# Initialize Terraform
echo "Initializing Terraform..."
terraform -chdir=infra init

# Create infrastructure and save the output
echo "Creating infrastructure..."
terraform -chdir=infra apply -auto-approve \
    | tee evidence/terraform_apply.txt

# Get values from Terraform
STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)
REPORT_URL=$(terraform -chdir=infra output -raw report_url)

# Run Ansible for the first time
echo "Running Ansible for the first time..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID"

# Run Ansible for the second time and save the output
echo "Running Ansible for the second time..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID" \
    | tee evidence/ansible_run2.txt

# Check the report and save the result
echo "Checking report..."
python3 tools/check_report.py "$REPORT_URL" \
    | tee evidence/check_report.txt

# Save the published JSON summary
curl -fsS "$REPORT_URL/summary.json" \
    -o evidence/summary.json

echo "Pipeline completed successfully!"
