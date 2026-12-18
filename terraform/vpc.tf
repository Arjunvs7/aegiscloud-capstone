resource "aws_vpc" "aegiscloud" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "AegisCloud-VPC"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.aegiscloud.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "AegisCloud-Public-Subnet"
    Tier = "Public"
  }
}

resource "aws_subnet" "application" {
  vpc_id            = aws_vpc.aegiscloud.id
  cidr_block        = var.app_subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name = "AegisCloud-App-Private-Subnet"
    Tier = "Application"
  }
}

resource "aws_subnet" "database" {
  vpc_id            = aws_vpc.aegiscloud.id
  cidr_block        = var.database_subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name = "AegisCloud-Database-Private-Subnet"
    Tier = "Database"
  }
}

resource "aws_internet_gateway" "aegiscloud" {
  vpc_id = aws_vpc.aegiscloud.id

  tags = {
    Name = "AegisCloud-IGW"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.aegiscloud.id

  tags = {
    Name = "AegisCloud-Public-RT"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.aegiscloud.id
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.aegiscloud.id

  tags = {
    Name = "AegisCloud-Private-RT"
  }
}

resource "aws_route_table_association" "application" {
  subnet_id      = aws_subnet.application.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "database" {
  subnet_id      = aws_subnet.database.id
  route_table_id = aws_route_table.private.id
}
