provider "aws" {
  region     = "ap-south-1"
  
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
}
variable "subnet_cidr_block_1" {
  description = "CIDR block for the first subnet"
}
variable "subnet_cidr_block_2" {
  description = "CIDR block for the second subnet"
}

resource "aws_vpc" "development_vpc" {
 cidr_block = var.vpc_cidr_block  
 
 tags = {
  Name = "development"
  env_vpc = "dev"
 }
 
}

resource "aws_subnet" "dev_subnet-1" {
  vpc_id = aws_vpc.development_vpc.id 
  cidr_block = var.subnet_cidr_block_1 
  availability_zone = "ap-south-1a"
  
  tags = {
    Name = "dev-subnet-1" 
  }
}

data "aws_vpc" existing_vpc {
  default = true
}

output "default_vpc_id" {
  value = data.aws_vpc.existing_vpc.id
}


resource "aws_subnet" "dev_subnet-2" {
  vpc_id = aws_vpc.development_vpc.id 
  cidr_block = var.subnet_cidr_block_2 
  availability_zone = "ap-south-1a"

  tags = {
    Name = "dev-subnet-2" 
  }
}

output "dev_vpc_id" {
  value = aws_vpc.development_vpc.id 
}

output "dev_subnet_1_id" {
  value = aws_subnet.dev_subnet-1.id 
}

output "dev_subnet_2_id" {
  value = aws_subnet.dev_subnet-2.id 
}