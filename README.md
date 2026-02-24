# grafana-oncall-poc

Proof-of-concept infrastructure for running **Grafana OnCall on AWS** with:

- **Terraform** for cloud resources and secret generation.
- **Helm values templating** for the OnCall chart.
- **Chef scaffolding** for host configuration (currently placeholder-only).

> Current state: this repo is still POC quality. It contains useful building blocks, but it is **not yet production-ready**.

## What this repo currently provisions

From the Terraform configuration, the intended stack includes:

- EC2 instance (Ubuntu AMI lookup).
- RDS MySQL.
- ElastiCache Redis.
- Amazon MQ (RabbitMQ).
- EKS cluster + node group.
- AWS Secrets Manager secret with generated credentials.
- Rendered `helm/values.yaml` from `helm/values.yaml.tpl`.

See architecture notes in [`docs/architecture.md`](docs/architecture.md).

## Quick start (POC)

## 1) Prerequisites

- Terraform `>= 1.5` (recommended).
- AWS CLI configured with credentials that can create networking, EKS, RDS, MQ, IAM, and Secrets Manager resources.
- `kubectl` and `helm`.

## 2) Configure AWS credentials

```bash
aws configure
aws sts get-caller-identity
```

## 3) Review Terraform variables

Edit defaults before first apply (especially `vpc_id`, region, and db username handling):

- `terraform/variables.tf`
- `terraform/main.tf`

## 4) Initialize and validate

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
```

## 5) Plan and apply

```bash
terraform plan -out tfplan
terraform apply tfplan
```

This will also render `helm/values.yaml` from Terraform's `template_file` data source.

## 6) Deploy External Secrets and chart values

After EKS is up and kubeconfig is configured:

```bash
kubectl create namespace grafana-oncall
kubectl apply -f helm/secretstore.yaml
kubectl apply -f helm/externalsecret.yaml
```

Then use the rendered `helm/values.yaml` with your preferred Grafana OnCall Helm chart install command.

---

## Disclaimer

This repository is a proof-of-concept and should be treated as a starting point, not a hardened deployment blueprint.