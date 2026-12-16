variable "project_name" {
    type = string
    default = "aws-dr-testing"
}

variable "environment" {
  type = string
  default = "lab"
}

variable "primary_region" {
  type = string
  default = "eu-south-2"
}

variable "dr_region" {
  type = string
  default = "eu-west-1"
}

variable "primary_vpc_cidr" {
  type = string
  default = "10.10.0.0/16"
}

variable "dr_vpc_cidr" {
  type = string
  default = "10.20.0.0/16"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_name" {
  type    = string
  default = "drplatform"
}

variable "db_username" {
  type    = string
  default = "dradmin"
}