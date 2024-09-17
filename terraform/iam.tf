
# Policy for AWS Secrets Manager access
resource "aws_iam_policy" "secrets_manager_access" {
  name = "SecretsManagerAccessPolicy-${var.environment}-${formatdate("YYYYMMDD-HHMMSS", timestamp())}"
  description = "Policy for accessing secrets from AWS Secrets Manager"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "secretsmanager:GetSecretValue"
        ],
        Resource = "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:grafana_oncall_secrets"
      }
    ]
  })
}

# Policy for EKS Kubes Worker Nodes
resource "aws_iam_policy" "custom_eks_worker_policy" {
  name = "CustomEKSWorkerPolicy-${var.environment}-${formatdate("YYYYMMDD-HHMMSS", timestamp())}"
  description = "A custom policy with minimal permissions for EKS worker nodes"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "iam:GetRole",
          "iam:PassRole"
        ],
        "Resource": "*"
      }
    ]
  })
}

# Attach the custom policy to the EKS worker role
resource "aws_iam_role_policy_attachment" "custom_eks_worker_policy_attachment" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = aws_iam_policy.custom_eks_worker_policy.arn
}


# IAM role for EKS Kubes Worker Nodes
resource "aws_iam_role" "eks_worker_role" {
  name = "eks-worker-role"

  assume_role_policy = jsonencode(
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Principal": {
            "Service": "ec2.amazonaws.com"
          },
          "Action": "sts:AssumeRole"
        }
      ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "ec2_container_registry_readonly" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}


# IAM role for EKS Kubes Cluster
resource "aws_iam_role" "aws_eks_cluster_role" {
  name = "eks-cluster-role"

  assume_role_policy = jsonencode(
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Action": "sts:AssumeRole",
          "Principal": {
            "Service": "eks.amazonaws.com"
          },
          "Effect": "Allow",
          "Sid": ""
        }
      ]
    }
  )
}


# Attach required policies to the IAM role
resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.aws_eks_cluster_role.name
}

resource "aws_iam_role_policy_attachment" "eks_service_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
  role       = aws_iam_role.aws_eks_cluster_role.name

/*
  tags = {
    tag-key = "tag-value"
  }
*/
}