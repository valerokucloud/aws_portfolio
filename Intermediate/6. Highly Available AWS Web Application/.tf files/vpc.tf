# VPC
  resource "aws_vpc" "main" {
    cidr_block           = var.vpc_cidr
    enable_dns_support   = true
    enable_dns_hostnames = true

    tags = {
      Name = "${var.project_name}-vpc"
    }
}

# AZs
  data "aws_availability_zones" "AZs" {
    state = "available"
}

# Public subnets
  resource "aws_subnet" "public_a" {
    vpc_id                  = aws_vpc.main.id
    cidr_block              = "10.0.1.0/24"
    availability_zone       = data.aws_availability_zones.AZs.names[0]
    map_public_ip_on_launch = true

    tags = {
      Name = "${var.project_name}-public-a"
    }
}

  resource "aws_subnet" "public_b" {
    vpc_id                  = aws_vpc.main.id
    cidr_block              = "10.0.2.0/24"
    availability_zone       = data.aws_availability_zones.AZs.names[1]
    map_public_ip_on_launch = true

    tags = {
      Name = "${var.project_name}-public-b"
    }
}

# Private subnets
  resource "aws_subnet" "private_a" {
    vpc_id            = aws_vpc.main.id
    cidr_block        = "10.0.11.0/24"
    availability_zone = data.aws_availability_zones.AZs.names[0]

    tags = {
      Name = "${var.project_name}-private-a"
    }
  }

  resource "aws_subnet" "private_b" {
    vpc_id            = aws_vpc.main.id
    cidr_block        = "10.0.12.0/24"
    availability_zone = data.aws_availability_zones.AZs.names[1]

    tags = {
      Name = "${var.project_name}-private-b"
    }
  }

  # Internet GW:
  resource "aws_internet_gateway" "main" {
    vpc_id = aws_vpc.main.id

    tags = {
      Name = "${var.project_name}-IGW"
    }
}

