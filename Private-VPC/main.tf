# ------------------------ Variables ------------------------
variable "my_ip" {
  description = "Public IPv4 of the machine you SSH from, without /32"
  type        = string
}

variable "aws_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

# ------------------------ VPC ------------------------
resource "aws_vpc" "Demo-vpc" {
  cidr_block           = "10.54.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = { Name = "demo-vpc" }
}

# ------------------------ Subnets ------------------------
resource "aws_subnet" "Demo-pub-subnet-1" {
  vpc_id            = aws_vpc.Demo-vpc.id
  cidr_block        = "10.54.1.0/24"
  availability_zone = "ap-south-1a"

  tags = { Name = "demo-public-1a" }
}

resource "aws_subnet" "Demo-public-subnet-1" {
  vpc_id            = aws_vpc.Demo-vpc.id
  cidr_block        = "10.54.2.0/24"
  availability_zone = "ap-south-1b"

  tags = { Name = "demo-public-1b" }
}

resource "aws_subnet" "Demo-private-subnet-1" {
  vpc_id            = aws_vpc.Demo-vpc.id
  cidr_block        = "10.54.11.0/24"
  availability_zone = "ap-south-1a"

  tags = { Name = "demo-private-1a" }
}

resource "aws_subnet" "Demo-private-subnet-2" {
  vpc_id            = aws_vpc.Demo-vpc.id
  cidr_block        = "10.54.12.0/24"
  availability_zone = "ap-south-1b"

  tags = { Name = "demo-private-1b" }
}

# ------------------------ Internet Gateway ------------------------
resource "aws_internet_gateway" "Demo_igw" {
  vpc_id = aws_vpc.Demo-vpc.id

  tags = { Name = "demo-igw" }
}

# ------------------------ Public route table ------------------------
resource "aws_route_table" "route_table" {
  vpc_id = aws_vpc.Demo-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Demo_igw.id
  }

  tags = { Name = "demo-public-rt" }
}

resource "aws_route_table_association" "route_table_associate-public-subnet-1" {
  subnet_id      = aws_subnet.Demo-pub-subnet-1.id
  route_table_id = aws_route_table.route_table.id
}

resource "aws_route_table_association" "route_table_associate-public-subnet-2" {
  subnet_id      = aws_subnet.Demo-public-subnet-1.id
  route_table_id = aws_route_table.route_table.id
}

# ------------------------ NAT Gateway ------------------------
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = { Name = "demo-nat-eip" }
}

resource "aws_nat_gateway" "Demo-nat-gateway" {
  subnet_id     = aws_subnet.Demo-pub-subnet-1.id
  allocation_id = aws_eip.nat.id

  tags = { Name = "demo-nat" }

  depends_on = [aws_internet_gateway.Demo_igw]
}

# ------------------------ Private route table ------------------------
resource "aws_route_table" "Private-route-table" {
  vpc_id = aws_vpc.Demo-vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.Demo-nat-gateway.id
  }

  tags = { Name = "demo-private-rt" }
}

resource "aws_route_table_association" "route_table_associate-private-subnet-1" {
  subnet_id      = aws_subnet.Demo-private-subnet-1.id
  route_table_id = aws_route_table.Private-route-table.id
}

resource "aws_route_table_association" "route_table_associate-private-subnet-2" {
  subnet_id      = aws_subnet.Demo-private-subnet-2.id
  route_table_id = aws_route_table.Private-route-table.id
}

# ------------------------ Public EC2 security group ------------------------
resource "aws_security_group" "bastion" {
  name   = "demo-bastion-sg"
  vpc_id = aws_vpc.Demo-vpc.id

  tags = { Name = "demo-public-ec2-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = "${var.my_ip}/32"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "bastion_http" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "bastion_all" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ------------------------ Private EC2 security group ------------------------
resource "aws_security_group" "Demo-ec2-sg" {
  name   = "demo-ec2-sg"
  vpc_id = aws_vpc.Demo-vpc.id

  tags = { Name = "demo-private-ec2-sg" }
}

# HTTP only from the public EC2
resource "aws_vpc_security_group_ingress_rule" "ec_http" {
  security_group_id            = aws_security_group.Demo-ec2-sg.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# SSH only from the public EC2
resource "aws_vpc_security_group_ingress_rule" "private_ssh" {
  security_group_id            = aws_security_group.Demo-ec2-sg.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "Ec2_all_traffic" {
  security_group_id = aws_security_group.Demo-ec2-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ------------------------ Key pair and AMI ------------------------
resource "aws_key_pair" "demo-keypair" {
  key_name   = "demo-keypair"
  public_key = file(pathexpand("~/.ssh/deployer-key.pub"))
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ------------------------ Public EC2 ------------------------
resource "aws_instance" "Demo-ec2-instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.aws_instance_type
  subnet_id                   = aws_subnet.Demo-public-subnet-1.id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = aws_key_pair.demo-keypair.key_name
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
  EOF

  user_data_replace_on_change = true

  depends_on = [
    aws_route_table_association.route_table_associate-public-subnet-2,
    aws_vpc_security_group_egress_rule.bastion_all
  ]

  tags = { Name = "demo-public-ec2" }
}

# ------------------------ Private EC2 ------------------------
resource "aws_instance" "private" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.aws_instance_type
  subnet_id              = aws_subnet.Demo-private-subnet-1.id
  vpc_security_group_ids = [aws_security_group.Demo-ec2-sg.id]
  key_name               = aws_key_pair.demo-keypair.key_name

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    echo "Hello from private EC2" > /var/www/html/index.html
  EOF

  user_data_replace_on_change = true

  depends_on = [
    aws_route_table_association.route_table_associate-private-subnet-1,
    aws_vpc_security_group_egress_rule.Ec2_all_traffic
  ]

  tags = { Name = "demo-private-ec2" }
}


#-------------------EC2 instance in ----------------------------------------
#Demo-pub-subnet-1


resource "aws_security_group" "Demo-ec2-sg-public-subnet-1" {
  name   = "demo-ec2-sg-public-subnet-1"
  vpc_id = aws_vpc.Demo-vpc.id

  tags = { Name = "Demo-ec2-in Demo-pub-subnet-1 " }

}
resource "aws_vpc_security_group_ingress_rule" "Demo-pub-sub-1" {
    security_group_id = aws_security_group.Demo-ec2-sg-public-subnet-1.id
    cidr_ipv4 = "${var.my_ip}/32"
    from_port         = 22
    to_port           = 22
    ip_protocol       = "tcp"

}
resource "aws_vpc_security_group_ingress_rule" "Demo-pub-sub-1-http" {
  security_group_id = aws_security_group.Demo-ec2-sg-public-subnet-1.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# egress: all outgoing traffic
resource "aws_vpc_security_group_egress_rule" "Demo-pub-sub-1-all" {
  security_group_id = aws_security_group.Demo-ec2-sg-public-subnet-1.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "public_ec2_instance_Demo-pub-subnet-1" {
    ami            = data.aws_ami.ubuntu.id
    instance_type = var.aws_instance_type
    subnet_id = aws_subnet.Demo-pub-subnet-1.id
    vpc_security_group_ids = [aws_security_group.Demo-ec2-sg-public-subnet-1.id]
    key_name = aws_key_pair.demo-keypair.key_name
    associate_public_ip_address = true

    tags = {
        Name = "Demo-ec2-in Demo-pub-subnet-1"
    }
}

# ------------------------ Outputs ------------------------

output "Demo-pub-subnet-1-public-ip" {
    value = aws_instance.public_ec2_instance_Demo-pub-subnet-1.public_ip
}

output "public_ec2_ip" {
  value = aws_instance.Demo-ec2-instance.public_ip
}

output "private_ec2_ip" {
  value = aws_instance.private.private_ip
}
