terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.31.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

#create a VPC
resource "aws_vpc" "my-vpc" {
  cidr_block = "10.0.0.0/16"
    tags = {
        Name = "my-vpc"
    }
}

#create a private subnet
resource "aws_subnet" "private-subnet" {
    cidr_block = "10.0.1.0/24"
    vpc_id = aws_vpc.my-vpc.id
    tags = {
        Name = "private-subnet"
    }  
  
}

#create a public subnet
resource "aws_subnet" "public-subnet" {
    cidr_block = "10.0.2.0/24"
    vpc_id = aws_vpc.my-vpc.id
    tags = {
        Name = "public-subnet"
    }  
}

#create an internet gateway
resource "aws_internet_gateway" "my-igw" {
    vpc_id = aws_vpc.my-vpc.id
    tags = {
        Name = "my-igw"
    }  
}

#create a route table for public subnet
resource "aws_route_table" "public-rt" {
    vpc_id = aws_vpc.my-vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.my-igw.id
    }
}
resource "aws_route_table_association" "public-sub" {
    subnet_id = aws_subnet.public-subnet.id
    route_table_id = aws_route_table.public-rt.id
}

#create a instance
resource "aws_instance" "my-instance" {
    ami = "ami-0c55b45a85c17092d"
    instance_type = "t2.micro"
    subnet_id = aws_subnet.public-subnet.id
    tags = {
        Name = "my-instance"
    }
}