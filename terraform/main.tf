
# How can I dynamically pull the ami data?
# Fetch the most recent Ubuntu 20.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical's AWS account ID for Ubuntu
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

/*
# Fetch default VPC ID
data "aws_vpc" "selected_vpc" {
  filter {
    name   = "tag:Name"
    values = ["default"] # If VPC has no tags, will this work?
  }
}
*/

# Fetch Subnet IDs from AWS dynamically
data "aws_subnets" "all_subnets" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }

  filter {
    name = "availability-zone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d", "us-east-1f"]
  }
}

# Fetch values for values.yaml file
data "aws_db_instance" "grafana_oncall_db" {
  db_instance_identifier = aws_db_instance.grafana_oncall_db.id
}

data "template_file" "helm_values" {
  template = file("${path.module}/../helm/values.yaml.tpl")

  vars = {
    db_endpoint = aws_db_instance.grafana_oncall_db.endpoint
    db_name = var.db_name
    db_username = var.db_username
    db_password = var.db_password
    redis_endpoint = aws_elasticache_cluster.grafana_oncall_cache.cache_nodes[0].address
    redis_password = var.redis_password
  }
}


# Fetch the current AWS account ID
data "aws_caller_identity" "current" {}

# Fetch AWS Secrets Manager Secrets
data "aws_secretsmanager_secret_version" "grafana_oncall_secrets" {
  secret_id = "grafana_oncall_secrets"
}

locals {
  db_username    = jsondecode(data.aws_secretsmanager_secret_version.grafana_oncall_secrets.secret_string)["db_username"]
  db_password    = jsondecode(data.aws_secretsmanager_secret_version.grafana_oncall_secrets.secret_string)["db_password"]
  mq_username    = jsondecode(data.aws_secretsmanager_secret_version.grafana_oncall_secrets.secret_string)["mq_username"]
  mq_password    = jsondecode(data.aws_secretsmanager_secret_version.grafana_oncall_secrets.secret_string)["mq_password"]
  redis_password = jsondecode(data.aws_secretsmanager_secret_version.grafana_oncall_secrets.secret_string)["redis_password"]
}

# RESOURCES

# AWS EC2 Instance
# Define the EC2 instance using the dynamically fetched AMI
resource "aws_instance" "grafana_oncall" {
  ami           = data.aws_ami.ubuntu.id  # Use the dynamically fetched AMI ID here
  instance_type = var.instance_type

  tags = {
    Name = "Grafana-OnCall-Instance"
  }
}

# AWS Elasticache
resource "aws_elasticache_cluster" "grafana_oncall_cache" {
  cluster_id           = "grafana-oncall-redis"
  engine               = "redis"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  # parameter_group_name = "default.redis3.2"
  # engine_version       = "3.2.10"
  port                 = 6379
  security_group_ids   = [aws_security_group.grafana_oncall_sg.id]
}

# AWS RabbitMQ
resource "aws_mq_broker" "grafana_oncall_mq" {
  broker_name = "grafana-oncall-broker"

/*
  configuration {
    id       = aws_mq_configuration.test.id
    revision = aws_mq_configuration.test.latest_revision
  }
*/

  engine_type        = "RabbitMQ"
  engine_version     = "3.12.13"
  storage_type       = "ebs"
  host_instance_type = "mq.t3.micro"
  security_groups    = [aws_security_group.grafana_oncall_sg.id]
  publicly_accessible = false

  user {
    username = local.mq_username
    password = local.mq_password
  }
}

# EKS for Kubes (terraform website includes IAM role example for EKS cluster)
resource "aws_eks_cluster" "grafana_oncall_cluster" {
  name     = "grafana-oncall-cluster"
  role_arn = aws_iam_role.aws_eks_cluster_role.arn

  vpc_config {
    subnet_ids = data.aws_subnets.all_subnets.ids
  }

/*
  # Ensure that IAM Role permissions are created before and deleted after EKS Cluster handling.
  # Otherwise, EKS will not be able to properly delete EKS managed EC2 infrastructure such as Security Groups.
  depends_on = [
    aws_iam_role_policy_attachment.example-AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.example-AmazonEKSVPCResourceController,
  ]
*/
}

# EKS Node Group for Kubes
resource "aws_eks_node_group" "grafana_oncall_nodes" {
  cluster_name    = aws_eks_cluster.grafana_oncall_cluster.name
  node_group_name = "grafana-oncall-nodes"
  node_role_arn   = aws_iam_role.eks_worker_role.arn # Use the ARN of the worker role
  subnet_ids      = data.aws_subnets.all_subnets.ids

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 1
  }

  instance_types = ["t3.medium"]

  tags = {
    Name = "grafana-oncall-node-group"
  }

  depends_on = [
    aws_iam_role.eks_worker_role,
    aws_iam_role.aws_eks_cluster_role
  ]
}

# Subnet group for RDS instance
resource "aws_db_subnet_group" "grafana_oncall_subnet_group" {
  name       = "grafana-oncall-db-subnet-group"
  subnet_ids = data.aws_subnets.all_subnets.ids # dynamically fetched

  tags = {
    Name = "grafana-oncall-db-subnet-group"
  }
}

# AWS Database MySQL
resource "aws_db_instance" "grafana_oncall_db" {
  allocated_storage      = 10
  identifier             = var.db_name
  db_name                = var.db_name
  username               = local.db_username
  password               = local.db_password
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  storage_type           = "gp2"
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.grafana_oncall_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.grafana_oncall_subnet_group.name
  skip_final_snapshot    = true
}

# Security Group (basic?)
resource "aws_security_group" "grafana_oncall_sg" {
  name        = "grafana-oncall-sg"
  description = "Security group for Grafana OnCall resources"
  vpc_id      = var.vpc_id # Replace with actual VPC ID??? How can default VPC and Chef for all Bethel branches have the same VPC ID?

  # Allow inbound access to RDS MySQL port 3306 from all IPs (use restrictive CIDR range for production)
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow inbound access to Redis port 6379 from all IPs (use restrictive CIDR range for production)
  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound rules
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Save the generated values.yaml content to file (Is this the right approach?)
resource "local_file" "rendered_values" {
  content = data.template_file.helm_values.rendered
  filename = "${path.module}/../helm/values.yaml"
}



/*
resource "aws_db_instance" "grafana_oncall_db" {
  allocated_storage             = 10
  db_name                       = "mydb"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t3.micro"
  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.example.key_id
  username                      = "foo"
  parameter_group_name          = "default.mysql8.0"
}
*/

/*
resource "aws_instance" "grafana_oncall" {
  ami = "data.aws_ami.ubuntu.id"
  instance_type = var.instance_type

  tags = {
    Name = "Grafana-OnCall-Instance"
  }
}
*/