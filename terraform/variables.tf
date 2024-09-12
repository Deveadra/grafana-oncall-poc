
variable "aws_region" {
  description = "The AWS region for resource deployment"
  default = "us-east-1"
}

/*
variable "aws_profile" {
  description = "The AWS CLI profile in use"
  default = "default"
}
*/

variable "instance_type" {
  description = "The EC2 instance type"
  default = "t2.micro"
}

variable "db_name" {
  description = "The name of the AWS RDS database"
  default = "grafana_oncall_db"
}

variable "db_username" {
  description = "The username for the RDS database"
  type = string
  default = "grafana_admin"
}

variable "db_password" {
  description = "The password for the RDS database"
  type = string
  default = "Password1!"
}

variable "mq_username" {
  description = "The username for the RabbitMQ broker"
  default = "ExampleUser"
}

variable "mq_password" {
  description = "The password for the RabbitMQ broker"
  default = "MindTheGap"
}

variable "eks_subnets" {
  description = "The subnet IDs for EKS cluster"
  type = list(string)
  default = []
}

