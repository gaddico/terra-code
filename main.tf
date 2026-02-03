provider "aws" {
  region = "us-gov-west-1"
}

data "aws_vpc" "existing" {
  id = "vpc-0a2f62302ab852b54"
}

data "aws_subnet" "existing" {
  id = "subnet-011acd22b3ef604d5"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

data "aws_iam_instance_profile" "managed_instance" {
  name = "ManagedInstanceRole"
}

resource "aws_security_group" "ec2_sg" {
  name   = "govcloud-ec2-sg"
  vpc_id = data.aws_vpc.existing.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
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

resource "aws_instance" "ec2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = data.aws_subnet.existing.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  key_name               = "georges.kp"

  iam_instance_profile = data.aws_iam_instance_profile.managed_instance.name

  metadata_options {
    http_tokens = "required" # IMDSv2
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "govcloud-ec2"
  }
}
