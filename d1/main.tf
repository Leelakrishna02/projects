# resource "aws_vpc" "vpc-1" {
#   cidr_block = "10.0.0.0/16"  
#   tags = {
#     Name = "vpc-1"
#   }
# }

# resource "aws_subnet" "subnet-1" {
#   vpc_id     = aws_vpc.vpc-1.id
#   cidr_block = "10.0.1.0/24"  
#   map_public_ip_on_launch = true
#   availability_zone = "ap-south-1a"
#   tags = {
#     Name = "subnet-1"
#   }
# }

# resource "aws_internet_gateway" "owl" {
#   vpc_id = aws_vpc.vpc-1.id

#   tags = {
#     Name = "owl"
#   }
# }

# resource "aws_route_table" "nun" {
#   vpc_id = aws_vpc.vpc-1.id

#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.owl.id
#   }

#   tags = {
#     Name = "nun"
#   }
# }

# resource "aws_route_table_association" "subnet_association" {
#   subnet_id      = aws_subnet.subnet-1.id
#   route_table_id = aws_route_table.nun.id
# }

# resource "aws_security_group" "MyGroup" {
#   vpc_id = aws_vpc.vpc-1.id
#   name   = "MyGroup"
#   description = "MyGroup"

#   ingress {
#     description = "HTTPS"
#     from_port   = 443
#     to_port     = 443
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#    ingress {
#     description = "HTTP"
#     from_port   = 80
#     to_port     = 80
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#   ingress {
#     description = "ssh"
#     from_port   = 22
#     to_port     = 22
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = {
#     Name = "MyGroup"
#   }
# }

# resource "aws_instance" "web" {
#   count         = 3
#   ami           = "ami-00bb6a80f01f03502"
#   instance_type = "t2.micro"
#   subnet_id     = aws_subnet.subnet-1.id
#   associate_public_ip_address = true
#   vpc_security_group_ids = [aws_security_group.MyGroup.id]
# #   key_name = "tf_key"

#   tags = {
#     Name = "Hellovp-${count.index + 1}"  
#   }
# }

# resource "aws_key_pair" "tf_key" {
#   key_name   = "tf_key"
#   public_key = tls_private_key.rsa.public_key_openssh
# }

# resource "tls_private_key" "rsa" {
#   algorithm = "RSA"
#   rsa_bits  = 4096
# }

# resource "local_file" "tf_key" {
#   content  = tls_private_key.rsa.private_key_pem
#   filename = "tfkey"
# }



# resource "aws_vpc" "my_vpc" {
#   cidr_block = "172.16.0.0/16"
#   enable_dns_support = true
#   enable_dns_hostnames = true

#   tags = {
#     Name = "tf-example"
#   }
# }

# resource "aws_subnet" "my_subnet" {
#   vpc_id            = aws_vpc.my_vpc.id
#   cidr_block        = "172.16.10.0/24"
#   map_public_ip_on_launch = true
#   availability_zone = "ap-south-1a"

#   tags = {
#     Name = "tf-example"
#   }
# }

# resource "aws_network_interface" "foo" {
#   subnet_id   = aws_subnet.my_subnet.id
#   private_ips = ["172.16.10.100"]
#   associate_public_ip_address = true
#   tags = {
#     Name = "primary_network_interface"
#   }
# }

# resource "aws_instance" "foo" {
#   ami           = "ami-005e54dee72cc1d00" # us-west-2
#   instance_type = "t2.micro"
#   subnet_id = aws_subnet.my_subnet.id
#   associate_public_ip_address = true
  

#   network_interface {
#     network_interface_id = aws_network_interface.foo.id
#     device_index         = 0
#   }

#   credit_specification {
#     cpu_credits = "unlimited"
#   }
# }



provider "aws" {
  region = "ap-south-1"  
}

# Create VPC
resource "aws_vpc" "my_vpc" {
  cidr_block           = "172.16.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "tf-example-vpc"
  }
}

resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "tf-example-igw"
  }
}

# Create a public subnet
resource "aws_subnet" "my_subnet" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "172.16.10.0/24"
  map_public_ip_on_launch = true  # Ensures instances in this subnet get a public IP
  availability_zone       = "ap-south-1a"

  tags = {
    Name = "tf-example-subnet"
  }
}

# Create a Route Table for the public subnet
resource "aws_route_table" "my_route_table" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id  # Route all traffic to the internet gateway
  }

  tags = {
    Name = "tf-example-route-table"
  }
}

# Associate the Route Table with the Subnet
resource "aws_route_table_association" "my_route_assoc" {
  subnet_id      = aws_subnet.my_subnet.id
  route_table_id = aws_route_table.my_route_table.id
}

# Security Group to allow SSH and HTTP access
resource "aws_security_group" "my_sg" {
  vpc_id = aws_vpc.my_vpc.id

  # Allow SSH (port 22) access from anywhere
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP (port 80) access from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tf-example-sg"
  }
}

# Create an EC2 instance with a public IP
resource "aws_instance" "my_instance" {
  ami                    = "ami-005e54dee72cc1d00"  # Replace with latest AMI ID for your region
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.my_subnet.id
  associate_public_ip_address = true  # Ensures instance gets a public IP
  security_groups        = [aws_security_group.my_sg.name]

  credit_specification {
    cpu_credits = "unlimited"
  }

  tags = {
    Name = "tf-example-instance"
  }
}

