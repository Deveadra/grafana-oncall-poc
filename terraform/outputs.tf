
output "instance_id" {
  description = "The Grafana OnCall EC2 instance ID"
  value = aws_instance.grafana_oncall.id
}

output "instance_public_ip" {
  description = "The Grafana OnCall EC2 instance public IP address"
  value = "aws_instance.grafana_oncall.public_ip"
}

output "db_endpoint" {
  description = "The endpoint of the RDS MySQL db instance"
  value = aws_db_instance.grafana_oncall_db.endpoint
}

output "grafana_oncall_redis_endpoint" {
  description = "The endpoint of the Redis cache instance"
  value       = aws_elasticache_cluster.grafana_oncall_cache.cache_nodes[0].address
}

output "eks_endpoint" {
  description = "The endpoint of the EKS Kubes instance"
  value = aws_eks_cluster.grafana_oncall_cluster.endpoint
}

output "kubeconfig-certificate-authority-data" {
  description = "The certificate authority data for the EKS cluster"
  value       = aws_eks_cluster.grafana_oncall_cluster.certificate_authority[0].data
}

output "rabbitmq_broker_url" {
  description = "The URL for the RabbitMQ broker"
  value = aws_mq_broker.grafana_oncall_mq.broker_name
}

output "grafana_oncall_all_subnets_ids" {
  description = "The list of all subnet IDs in the VPC"
  value       = data.aws_subnets.all_subnets.ids
}

/*
output "vpc_ids" {
  description = "The ID of the selected VPC"
  value       = data.aws_vpc.selected_vpc.id
}
*/