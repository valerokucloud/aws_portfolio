# ============================================================
# DR - PUBLIC ROUTE TABLE
# ============================================================

resource "aws_route_table" "dr_public" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dr.id
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-public-rt"
  }
}


resource "aws_route_table_association" "dr_public_1" {
  provider = aws.dr

  subnet_id      = aws_subnet.dr_public_1.id
  route_table_id = aws_route_table.dr_public.id
}


resource "aws_route_table_association" "dr_public_2" {
  provider = aws.dr

  subnet_id      = aws_subnet.dr_public_2.id
  route_table_id = aws_route_table.dr_public.id
}


# ============================================================
# DR - PRIVATE ROUTE TABLE
# ============================================================

resource "aws_route_table" "dr_private" {
  provider = aws.dr

  vpc_id = aws_vpc.dr.id

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-private-rt"
  }
}


resource "aws_route_table_association" "dr_private_1" {
  provider = aws.dr

  subnet_id      = aws_subnet.dr_private_1.id
  route_table_id = aws_route_table.dr_private.id
}


resource "aws_route_table_association" "dr_private_2" {
  provider = aws.dr

  subnet_id      = aws_subnet.dr_private_2.id
  route_table_id = aws_route_table.dr_private.id
}