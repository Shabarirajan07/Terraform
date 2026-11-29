terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# Mumbai region
provider "aws" {
  region = "ap-south-1"
}

# Singapore region
provider "aws" {
  alias  = "singapore"
  region = "ap-southeast-1"
}

# Find latest Amazon Linux 2023 AMI in Mumbai
data "aws_ami" "mumbai_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Find latest Amazon Linux 2023 AMI in Singapore
data "aws_ami" "singapore_linux" {
  provider    = aws.singapore
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# EC2 instance in Mumbai
resource "aws_instance" "mumbai" {
  ami           = data.aws_ami.mumbai_linux.id
  instance_type = "t3.micro"

  associate_public_ip_address = true

  tags = {
    Name = "Terraform-Mumbai-EC2"
  }
}

# EC2 instance in Singapore
resource "aws_instance" "singapore" {
  provider      = aws.singapore
  ami           = data.aws_ami.singapore_linux.id
  instance_type = "t3.micro"

  associate_public_ip_address = true

  tags = {
    Name = "Terraform-Singapore-EC2"
  }
}

# Output instance details
output "mumbai_instance_id" {
  value = aws_instance.mumbai.id
}

output "mumbai_public_ip" {
  value = aws_instance.mumbai.public_ip
}

output "singapore_instance_id" {
  value = aws_instance.singapore.id
}

output "singapore_public_ip" {
  value = aws_instance.singapore.public_ip
}
