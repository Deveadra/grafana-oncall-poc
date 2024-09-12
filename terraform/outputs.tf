
output "instance_id" {
  description = "The Grafana OnCall EC2 instance ID"
  value = aws_instance.grafana_oncall.id
}

output "instance_public_ip" {
  description = "The Grafana OnCall EC2 instance public IP address"
  value = "aws_instance.grafana_oncall.public_ip"
}