# ============================================================
# AVAILABILITY ZONES
# ============================================================

data "aws_availability_zones" "primary" {
  state = "available"
}

data "aws_availability_zones" "dr" {
  provider = aws.dr
  state    = "available"
}


# ============================================================
# PRIMARY VPC - eu-south-2
# ============================================================

resource "aws_vpc" "primary" {
  cidr_block = var.primary_vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-vpc"
  }
}


# ============================================================
# PRIMARY - AZ 1
# ============================================================

resource "aws_subnet" "primary_public_1" {
  vpc_id = aws_vpc.primary.id

  cidr_block        = "10.10.1.0/24"
  availability_zone = data.aws_availability_zones.primary.names[0]

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-public-1"
  }
}


resource "aws_subnet" "primary_private_1" {
  vpc_id = aws_vpc.primary.id

  cidr_block        = "10.10.11.0/24"
  availability_zone = data.aws_availability_zones.primary.names[0]

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-private-1"
  }
}


# ============================================================
# PRIMARY - AZ 2
# ============================================================

resource "aws_subnet" "primary_public_2" {
  vpc_id = aws_vpc.primary.id

  cidr_block        = "10.10.2.0/24"
  availability_zone = data.aws_availability_zones.primary.names[1]

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-public-2"
  }
}


resource "aws_subnet" "primary_private_2" {
  vpc_id = aws_vpc.primary.id

  cidr_block        = "10.10.12.0/24"
  availability_zone = data.aws_availability_zones.primary.names[1]

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-private-2"
  }
}


# ============================================================
# PRIMARY - INTERNET GATEWAY
# ============================================================

resource "aws_internet_gateway" "primary" {
  vpc_id = aws_vpc.primary.id

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-igw"
  }
}


# ============================================================
# PRIMARY - PUBLIC ROUTE TABLE
# ============================================================

resource "aws_route_table" "primary_public" {
  vpc_id = aws_vpc.primary.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.primary.id
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-public-rt"
  }
}


resource "aws_route_table_association" "primary_public_1" {
  subnet_id      = aws_subnet.primary_public_1.id
  route_table_id = aws_route_table.primary_public.id
}


resource "aws_route_table_association" "primary_public_2" {
  subnet_id      = aws_subnet.primary_public_2.id
  route_table_id = aws_route_table.primary_public.id
}


# ============================================================
# PRIMARY - PRIVATE ROUTE TABLE
# ============================================================

resource "aws_route_table" "primary_private" {
  vpc_id = aws_vpc.primary.id

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-private-rt"
  }
}


resource "aws_route_table_association" "primary_private_1" {
  subnet_id      = aws_subnet.primary_private_1.id
  route_table_id = aws_route_table.primary_private.id
}


resource "aws_route_table_association" "primary_private_2" {
  subnet_id      = aws_subnet.primary_private_2.id
  route_table_id = aws_route_table.primary_private.id
}


# ============================================================
# DR VPC - eu-west-1
# ============================================================

resource "aws_vpc" "dr" {
  provider = aws.dr

  cidr_block = var.dr_vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-vpc"
  }
}


# ============================================================
# DR - AZ 1
# ============================================================

resource "aws_subnet" "dr_public_1" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  cidr_block        = "10.20.1.0/24"
  availability_zone = data.aws_availability_zones.dr.names[0]

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-public-1"
  }
}


resource "aws_subnet" "dr_private_1" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  cidr_block        = "10.20.11.0/24"
  availability_zone = data.aws_availability_zones.dr.names[0]

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-private-1"
  }
}


# ============================================================
# DR - AZ 2
# ============================================================

resource "aws_subnet" "dr_public_2" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  cidr_block        = "10.20.2.0/24"
  availability_zone = data.aws_availability_zones.dr.names[1]

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-public-2"
  }
}


resource "aws_subnet" "dr_private_2" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  cidr_block        = "10.20.12.0/24"
  availability_zone = data.aws_availability_zones.dr.names[1]

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-private-2"
  }
}


# ============================================================
# DR - INTERNET GATEWAY
# ============================================================

resource "aws_internet_gateway" "dr" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-igw"
  }
}


