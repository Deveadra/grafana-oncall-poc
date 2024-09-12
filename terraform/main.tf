
resource "aws_instance" "grafana_oncall" {
  ami = ""
  instance_type = var.instance_type

  tags = {
    Name = "Grafana-OnCall-Instance"
  }
}