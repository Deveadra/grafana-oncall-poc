
#How can I dynamically pull the ami data?
# Fetch the most recent Ubuntu 20.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical's AWS account ID for Ubuntu
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

# Define the EC2 instance using the dynamically fetched AMI
resource "aws_instance" "grafana_oncall" {
  ami           = data.aws_ami.ubuntu.id  # Use the dynamically fetched AMI ID here
  instance_type = var.instance_type

  tags = {
    Name = "Grafana-OnCall-Instance"
  }
}


/*
resource "aws_instance" "grafana_oncall" {
  ami = "data.aws_ami.ubuntu.id"
  instance_type = var.instance_type

  tags = {
    Name = "Grafana-OnCall-Instance"
  }
}
*/