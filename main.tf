provider "aws" {
  region = "ap-south-1"
}

variable vpc_cidr_block {} 
variable subnet_cidr_block_1 {} 
variable env_prefix {}
variable my_ip {}
variable instance_type {}
variable availability_zone {}
variable public_key_location {}


resource "aws_vpc" "myapp_vpc" {
 cidr_block = var.vpc_cidr_block  
 
 tags = {
  Name = "${var.env_prefix}-vpc"
 }
}

resource "aws_subnet" "dev_subnet-1" {
  vpc_id = aws_vpc.myapp_vpc.id 
  cidr_block = var.subnet_cidr_block_1 
  availability_zone = "ap-south-1a"
  
  tags = {
    Name = "${var.env_prefix}-subnet-1"  
  }
}

resource "aws_route_table" "myapp_route_table" {
  vpc_id = aws_vpc.myapp_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myapp_igw.id
  }
  tags = {
    Name = "${var.env_prefix}-route-table"
  }
}

resource "aws_internet_gateway" "myapp_igw" {
  vpc_id = aws_vpc.myapp_vpc.id
  
  tags = {
    Name = "${var.env_prefix}-igw"
  }
}

resource "aws_route_table_association" "a_rtb_subnet" {
  subnet_id = aws_subnet.dev_subnet-1.id
  route_table_id = aws_route_table.myapp_route_table.id
}

resource "aws_security_group" "myapp_sg" {
  name = "${var.env_prefix}-sg"
  vpc_id = aws_vpc.myapp_vpc.id

  ingress {
    from_port = 22
    to_port = 22
    protocol = "TCP"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    from_port = 8080
    to_port = 8080
    protocol = "TCP"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    prefix_list_ids = []
  }

  tags = {
    Name = "${var.env_prefix}-sg"
  }

}

data "aws_ami" "latest_amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

output "aws_ami_id" {
  value = data.aws_ami.latest_amazon_linux.id 
  
}

resource "aws_key_pair" "ssh-key" {
  key_name   = "public-key"
  public_key = file(var.public_key_location)
  
  tags = {
    Name = "${var.env_prefix}-key-pair"
  }
}

resource "aws_instance" "myapp_server_ami" {
  ami = data.aws_ami.latest_amazon_linux.id
  instance_type = var.instance_type


  subnet_id = aws_subnet.dev_subnet-1.id
  vpc_security_group_ids = [aws_security_group.myapp_sg.id]
  availability_zone = var.availability_zone
  
  associate_public_ip_address = true
  
  key_name = aws_key_pair.ssh-key.key_name
  
  user_data = file("entry-script.sh")
  user_data_replace_on_change = true  

  tags = {
    Name = "${var.env_prefix}-server-ami"
  } 
}