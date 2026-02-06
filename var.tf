variable "project" { type = string }
variable "environment" { type = string }

variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "strapi_port" {
  type    = number
  default = 1337
}

variable "key_name" {
  type    = string
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "vpc_cidr" {
  type = string
}
