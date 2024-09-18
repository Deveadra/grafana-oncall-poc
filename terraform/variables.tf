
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

variable "environment" {
  description = "The name of the environment"
  default = "test"
}

variable "storage_class_name" {
  description = "The name of the storage class"
  default = "gp2"
}

variable "db_name" {
  description = "The name of the AWS RDS database"
  default = "grafana_oncall_db"
}

variable "vpc_id" {
  description = "The VPC ID for the EKS cluster"
  default = "vpc-10230a68"
}

/*
variable "db_username" {
  description = "The username for the RDS database"
  type = string
  sensitive = true
  default = "grafana_admin"
}

variable "db_password" {
  description = "The password for the RDS database"
  type = string
  sensitive = true
  default = "GrafanaPassword1!"
}

variable "mq_username" {
  description = "The username for the RabbitMQ broker"
  sensitive = true
  default = "ExampleUser"
}

variable "mq_password" {
  description = "The password for the RabbitMQ broker"
  sensitive = true
  default = "MindTheGap1!"
}

variable "vpc_id" {
  description = "The VPC ID for the EKS cluster"
  default = "vpc-10230a68"
}

/*
variable "eks_subnets" {
  description = "The subnet IDs for EKS cluster"
  type = list(string)
  default = []
}
*/


variable "eks_subnets" {
  description = "The subnet IDs for EKS cluster"
  type = list(string)
  default = ["subnet-c06ef4ef", "subnet-e07053ab"]
}

variable "subnet_count" {
  description = "The number of subnets to create in the VPC"
  default     = 2
}