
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

# RESOURCES

# AWS Instance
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
  parameter_group_name = "default.redis6.x"
  # parameter_group_name = "default.redis3.2"
  # engine_version       = "3.2.10"
  port                 = 6379
  security_group_ids   = [aws_security_group.grafana_oncall_sg.id]
}

# AWS RabbitMQ
resource "aws_mq_broker" "grafana_oncall_mq" {
  broker_name = "grafana-oncall-broker"

  configuration {
    id       = aws_mq_configuration.test.id
    revision = aws_mq_configuration.test.latest_revision
  }

  engine_type        = "ActiveMQ"
  engine_version     = "5.17.6"
  storage_type       = "ebs"
  host_instance_type = "mq.m5.large"
  security_groups    = [aws_security_group.test.id]

  user {
    username = "ExampleUser"
    password = "MindTheGap"
  }
}

# EKS for Kubes (terraform website includes IAM role example for EKS cluster)
resource "aws_eks_cluster" "grafana_oncall_cluster" {
  name     = "grafana-oncall-cluster"
  role_arn = aws_iam_role.aws_eks_cluster_role.arn

  vpc_config {
    subnet_ids = var.eks_subnets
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

output "endpoint" {
  value = aws_eks_cluster.example.endpoint
}

output "kubeconfig-certificate-authority-data" {
  value = aws_eks_cluster.example.certificate_authority[0].data
}

# AWS Database MySQL
resource "aws_db_instance" "grafana_oncall_db" {
  allocated_storage = 10
  db_name = var.db_name
  username = var.db_username
  password = var.db_username
  engine = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"
  storage_type = "gp2"
  publicly_accessible = false
  vpc_security_group_ids = [aws_security_group.grafana_oncall_sg.id]
  db_subnet_group_name = aws_db_subnet_group.grafana_oncall_subnet_group.name
  skip_final_snapshot = true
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