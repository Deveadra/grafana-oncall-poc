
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

/*
output "eks_endpoint" {
  description = "The endpoint of the EKS Kubes instance"
  value = aws_eks_cluster.example.endpoint
}
*/

output "kubeconfig-certificate-authority-data" {
  value = aws_eks_cluster.example.certificate_authority[0].data
}

output "rabbitmq_broker_url" {
  description = "The URL for the RabbitMQ broker"
  value = aws_mq_broker.grafana_oncall_mq.broker_name
}