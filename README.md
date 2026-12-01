# Terraform Docker Infrastructure Validation

This repository implements Option 4, **Automated Infrastructure Validation**, for the CIS 4930 Terraform and Docker assignment. It also provides a complete GitHub Actions CI/CD pipeline that deploys and verifies the environment automatically.

## What the project deploys

Terraform manages exactly these runtime resources:

- one custom Docker network named `cis4930-app-net`
- one custom-image Nginx container named `web`
- one Alpine validation container named `test-client`

Both containers join the same user-defined network. The validation container reaches the application at `http://web`, so communication uses Docker DNS and the container name instead of an IP address.

The web container:

- is built from `app/Dockerfile`
- includes a custom Nginx configuration and `/health` endpoint
- bind-mounts `site/index.html` read-only at `/usr/share/nginx/html/index.html`
- publishes container port 80 as `127.0.0.1:8080`

## Prerequisites

- Linux command line
- Terraform 1.6 or newer
- Docker Engine
- Git

Confirm the tools before deployment:

```bash
terraform version
docker version
docker ps
```

## Deploy

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=deployment.tfplan
terraform apply deployment.tfplan
```

The application is then available at <http://127.0.0.1:8080>.

## Verify

Inspect the two containers and their shared network:

```bash
docker ps
docker network inspect cis4930-app-net
```

Run the automated application and network test:

```bash
./test.sh
```

The script enters `test-client`, requests `http://web`, checks the mounted page content, and requests the custom `/health` endpoint. It exits with a nonzero status if any check fails.

Verify that the applied configuration is idempotent:

```bash
terraform plan
```

The expected result is `No changes. Your infrastructure matches the configuration.`

## Destroy

Collect verification evidence before cleanup, then remove all Terraform-managed resources:

```bash
terraform destroy
docker ps -a
docker network ls
```

## CI/CD pipeline

`.github/workflows/terraform-docker.yml` runs automatically for pushes and pull requests to `main`. The job:

1. checks out the repository and installs Terraform
2. checks formatting and validates the configuration
3. creates and applies a Terraform plan, which builds the custom Nginx image
4. inspects the image, containers, and network
5. tests both localhost access and container-name communication
6. runs a second plan and requires a no-change result
7. destroys the infrastructure and verifies cleanup

The manual `workflow_dispatch` trigger is also available for repeat verification.

## Project structure

```text
.
├── .github/workflows/terraform-docker.yml
├── app/
│   ├── Dockerfile
│   └── default.conf
├── site/index.html
├── main.tf
├── outputs.tf
├── versions.tf
└── test.sh
```

