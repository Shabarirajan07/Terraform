
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# Mumbai provider
provider "aws" {
  region = "ap-south-1"
}

# Singapore provider
provider "aws" {
  alias  = "singapore"
  region = "ap-southeast-1"
}

# Latest Amazon Linux 2023 AMI in Mumbai
data "aws_ami" "mumbai" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Latest Amazon Linux 2023 AMI in Singapore
data "aws_ami" "singapore" {
  provider    = aws.singapore
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Mumbai security group
resource "aws_security_group" "mumbai" {
  name        = "terraform-nginx-task2-mumbai"
  description = "Allow HTTP traffic"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Singapore security group
resource "aws_security_group" "singapore" {
  provider    = aws.singapore
  name        = "terraform-nginx-task2-singapore"
  description = "Allow HTTP traffic"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Mumbai EC2 with Nginx
resource "aws_instance" "mumbai" {
  ami                         = data.aws_ami.mumbai.id
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.mumbai.id]

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
    echo "<h1>Nginx Server - Mumbai</h1>" > /usr/share/nginx/html/index.html
  EOF

  tags = {
    Name = "Terraform-Nginx-Task2-Mumbai"
  }
}

# Singapore EC2 with Nginx
resource "aws_instance" "singapore" {
  provider                    = aws.singapore
  ami                         = data.aws_ami.singapore.id
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.singapore.id]

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
    echo "<h1>Nginx Server - Singapore</h1>" > /usr/share/nginx/html/index.html
  EOF

  tags = {
    Name = "Terraform-Nginx-Task2-Singapore"
  }
}

output "mumbai_public_ip" {
  value = aws_instance.mumbai.public_ip
}

output "singapore_public_ip" {
  value = aws_instance.singapore.public_ip
}
