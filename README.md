# CI/CD Pipeline Integration

## Overview

This project integrates GitHub Actions, Terraform and Docker
to automatically build, deploy and test a Flask application
with an Nginx reverse proxy.

The application and infrastructure are reused from the
previous Terraform assignment.

## Deployment Environment

Option A: Local Docker

The original deployment uses a self-hosted GitHub Actions
runner on Ubuntu WSL with Docker Desktop and Terraform.

The workflow also supports GitHub-hosted Ubuntu runners
for reproducing the deployment without a personal computer.

## CI/CD Workflow

The workflow is automatically triggered by a push to main.
It performs the following steps:

1. Checkout the repository.
2. Build the custom Flask Docker image.
3. Initialize and validate Terraform.
4. Plan and apply the infrastructure.
5. Verify the running Docker containers.
6. Test the homepage and health endpoint.

## Running the Pipeline

Open the Actions tab in GitHub and select CI/CD Pipeline.

Push a change to main or select Run workflow to execute
the pipeline manually.

GitHub-hosted Ubuntu is the default runner. For local
deployment, configure a trusted Linux self-hosted runner
in a private repository and set the repository variable
DEPLOY_RUNNER to self-hosted.

## Manual Deployment

Requirements: Docker, Terraform, Git and available port 18080.

```bash
docker build -t cicd-flask-image:1.0 .
mkdir -p "$HOME/.local/state/cicd-pipeline-integration"
terraform init -reconfigure \
  -backend-config="path=$HOME/.local/state/cicd-pipeline-integration/terraform.tfstate"
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Verification

```bash
docker ps --filter network=cicd-app-network
curl http://localhost:18080/
curl http://localhost:18080/health
```

Nginx exposes port 18080 on localhost. Flask communicates
internally through a custom Docker bridge network.

On GitHub-hosted runners, the application runs temporarily
inside the runner environment and is tested automatically.

## Cleanup

For a local deployment, run:

```bash
terraform destroy
```

Terraform state is stored outside the repository.
The original self-hosted runner was removed after successful
deployment and testing.

## Author

Dhanvanth Rayulu Ramayanam
