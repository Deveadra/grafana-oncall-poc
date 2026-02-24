# Architecture (current POC)

## High-level flow

1. Terraform provisions AWS resources (EKS, RDS, Redis, RabbitMQ, IAM, Secrets Manager).
2. Terraform creates/generates secrets and writes Helm values for OnCall.
3. Kubernetes manifests in `helm/` are applied to read secrets from AWS Secrets Manager.
4. Grafana OnCall is deployed with external Redis/MySQL backends.

## Components

- **Compute**
  - EKS cluster + node group for Kubernetes workloads.
  - Standalone EC2 instance (currently provisioned but unclear ownership/use in runtime architecture).

- **Data/State**
  - RDS MySQL.
  - ElastiCache Redis.
  - Amazon MQ (RabbitMQ).

- **Secrets**
  - AWS Secrets Manager stores generated passwords.
  - External Secrets Kubernetes integration pulls values into namespace secrets.

- **Config management**
  - Helm values template (`helm/values.yaml.tpl`) rendered by Terraform.
  - Chef cookbook exists but is currently placeholder-only.

## Recommended target architecture

1. Split Terraform into layers/modules:
   - `network`
   - `data-services` (RDS/Redis/MQ)
   - `eks-core`
   - `app-config`
2. Move to private subnets + NAT, no public ingress to stateful services.
3. Use IRSA for External Secrets Controller.
4. Keep generated secrets in Secrets Manager but explicitly manage rotation and ownership.
5. Add CI gates for formatting, validation, linting, and security scanning.