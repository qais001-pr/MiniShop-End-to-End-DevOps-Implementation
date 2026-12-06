resource "aws_vpc" "minishop-vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = var.vpc_name
  }
}

resource "aws_subnet" "public-subnet-1" {
  vpc_id                  = aws_vpc.minishop-vpc.id
  cidr_block              = var.public_subnet_cidr_block_1
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.vpc_name}-public-subnet-1"
  }
}


resource "aws_subnet" "public-subnet-2" {
  vpc_id                  = aws_vpc.minishop-vpc.id
  cidr_block              = var.public_subnet_cidr_block_2
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.vpc_name}-public-subnet-2"
  }
}


resource "aws_subnet" "public-subnet-3" {
  vpc_id                  = aws_vpc.minishop-vpc.id
  cidr_block              = var.public_subnet_cidr_block_3
  availability_zone       = "${var.region}c"
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.vpc_name}-public-subnet-3"
  }
}


resource "aws_subnet" "private-subnet-1" {
  vpc_id            = aws_vpc.minishop-vpc.id
  cidr_block        = var.private_subnet_cidr_block_1
  availability_zone = "${var.region}a"
  tags = {
    Name = "${var.vpc_name}-private-subnet-1",
    Tag = "PrivateSubnet"
  }
}

resource "aws_subnet" "private-subnet-2" {
  vpc_id            = aws_vpc.minishop-vpc.id
  cidr_block        = var.private_subnet_cidr_block_2
  availability_zone = "${var.region}b"
  tags = {
    Name = "${var.vpc_name}-private-subnet-2",
    Tag = "PrivateSubnet"
  }
}

resource "aws_subnet" "private-subnet-3" {
  vpc_id            = aws_vpc.minishop-vpc.id
  cidr_block        = var.private_subnet_cidr_block_3
  availability_zone = "${var.region}c"
  tags = {
    Name = "${var.vpc_name}-private-subnet-3",
    Tag = "PrivateSubnet"
  }
}


resource "aws_internet_gateway" "minishop-igw" {
  vpc_id = aws_vpc.minishop-vpc.id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

resource "aws_eip" "minishop-nat-eip" {
  region = var.region
  domain = "vpc"
  tags = {
    Name = "${var.vpc_name}-nat-eip"
  }
}

resource "aws_nat_gateway" "minishop-nat-gateway" {
  region         = var.region
  allocation_id  = aws_eip.minishop-nat-eip.id
  subnet_id      = aws_subnet.public-subnet-1.id
  tags = {
    Name = "${var.vpc_name}-nat-gateway"
  }
}

resource "aws_route_table" "public-route-table-minishop" {
  region = var.region
  vpc_id = aws_vpc.minishop-vpc.id
  
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.minishop-igw.id
  }
  tags = {
    Name = "public-route-table-${var.vpc_name}"
  }
}


resource "aws_route_table" "private-route-table-minishop" {
  region = var.region
  vpc_id = aws_vpc.minishop-vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.minishop-nat-gateway.id
  }
  tags = {
    Name = "private-route-table-${var.vpc_name}"
  }
}

resource "aws_route_table_association" "public-subnet-1-association" {
  subnet_id      = aws_subnet.public-subnet-1.id
  route_table_id = aws_route_table.public-route-table-minishop.id
}


resource "aws_route_table_association" "public-subnet-2-association" {
  subnet_id      = aws_subnet.public-subnet-2.id
  route_table_id = aws_route_table.public-route-table-minishop.id
}

resource "aws_route_table_association" "public-subnet-3-association" {
  subnet_id      = aws_subnet.public-subnet-3.id
  route_table_id = aws_route_table.public-route-table-minishop.id
}


resource "aws_route_table_association" "private-subnet-1-association" {
  subnet_id      = aws_subnet.private-subnet-1.id
  route_table_id = aws_route_table.private-route-table-minishop.id
}


resource "aws_route_table_association" "private-subnet-2-association" {
  subnet_id      = aws_subnet.private-subnet-2.id
  route_table_id = aws_route_table.private-route-table-minishop.id
}

resource "aws_route_table_association" "private-subnet-3-association" {
  subnet_id      = aws_subnet.private-subnet-3.id
  route_table_id = aws_route_table.private-route-table-minishop.id
}