# Secure Web Application using Terraform and Docker

## Project Option

Option 1: Secure Web Application (Nginx + Flask)

## Overview

This project uses Terraform to deploy a Flask web application
and an Nginx reverse proxy on a custom Docker bridge network.
Only Nginx is exposed to the host, while Flask communicates
internally using its container name. The Nginx configuration
is mounted as a read-only bind mount.

## Prerequisites

- Docker
- Terraform
- Git
- Available host port 8080

## Deployment

```bash
docker build -t secure-flask-app:1.0 .
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Verification

```bash
docker ps
docker network inspect secure-app-network
curl http://localhost:8080/
curl http://localhost:8080/health
docker exec secure-nginx wget -qO- http://flask-app:5000/health
docker inspect secure-nginx --format '{{json .Mounts}}'
docker port flask-app
```

The homepage displays the application message, and the health
endpoint returns a healthy status. Both containers communicate
through the custom Docker network. Flask has no published
host port.

## Idempotency

```bash
terraform plan
```

After successful deployment, the second plan reports no changes.

## Cleanup

```bash
terraform destroy
```

Terraform removes the managed containers and network.
Docker images are retained locally.

## Author

Dhanvanth Rayulu Ramayanam
