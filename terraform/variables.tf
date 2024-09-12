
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

}

variable "db_username" {

}

variable "db_password" {

}

variable "mq_username" {

}

variable "mq_password" {

}

variable "eks_subnets" {

}

