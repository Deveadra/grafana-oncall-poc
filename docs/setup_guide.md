# Setup guide (POC)

This guide is focused on getting the current proof-of-concept running with minimum surprises.

## 1. Prerequisites

- Terraform installed.
- AWS credentials configured locally.
- `kubectl`, `helm`, and AWS CLI installed.

## 2. Important pre-flight edits

Before running Terraform, address these items:

1. Define `db_username` as a Terraform variable (currently referenced but commented out).
2. Fix RabbitMQ credentials source (`local.mq_username`/`local.mq_password` currently unresolved).
3. Confirm `vpc_id` is valid for your target AWS account/region.
4. Review security group ingress rules and narrow CIDRs.

## 3. Terraform workflow

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out tfplan
terraform apply tfplan
```

## 4. EKS and kubectl context

The Terraform config includes a `null_resource` calling:

```bash
aws eks --region <region> update-kubeconfig --name grafana-oncall-cluster
```

After apply, confirm context:

```bash
kubectl config current-context
kubectl get nodes
```

## 5. External Secrets bootstrap

```bash
kubectl create namespace grafana-oncall
kubectl apply -f helm/secretstore.yaml
kubectl apply -f helm/externalsecret.yaml
```

> Note: current `SecretStore` expects an `aws-credentials` secret with static access keys. Prefer IRSA for long-term design.

## 6. Helm values generation

Terraform renders `helm/values.yaml` from `helm/values.yaml.tpl` via `local_file`.

Validate rendered values before install:

```bash
cat helm/values.yaml
```

Then install/upgrade OnCall chart with that values file.

## 7. Troubleshooting checklist

- `terraform validate` fails with missing variable/local: add missing variable definitions and locals.
- EKS cluster not reachable: verify IAM permissions and `aws eks update-kubeconfig` execution.
- ExternalSecret not syncing: check External Secrets controller logs and AWS auth method.