resource "aws_vpc" "learn_vpc" {
  cidr_block           = "10.123.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "dev-vpc"
  }
}

resource "aws_subnet" "learn_public_subnet" {
  vpc_id                  = aws_vpc.learn_vpc.id
  cidr_block              = "10.123.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-west-2a"

  tags = {
    Name = "dev-public-subnet"
  }
}

resource "aws_internet_gateway" "learn_gateway" {
  vpc_id = aws_vpc.learn_vpc.id

  tags = {
    Name = "dev-igw"
  }
}

resource "aws_route_table" "learn_public_rt" {
  vpc_id = aws_vpc.learn_vpc.id

  tags = {
    Name = "dev-public-rt"
  }
}

resource "aws_route" "default_route" {
  route_table_id         = aws_route_table.learn_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.learn_gateway.id
}

resource "aws_route_table_association" "learn_public_assoc" {
  subnet_id      = aws_subnet.learn_public_subnet.id
  route_table_id = aws_route_table.learn_public_rt.id
}

resource "aws_security_group" "learn_sg" {
  name        = "dev-sg"
  description = "dev security group"
  vpc_id      = aws_vpc.learn_vpc.id

}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.learn_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "<public-ip>/32"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic" {
  security_group_id = aws_security_group.learn_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "<public-ip>/32"
}

resource "aws_key_pair" "learn_auth" {
  key_name   = "learn_aws_key"
  public_key = file("~/.ssh/learn_aws_key.pub")
}

resource "aws_instance" "learn_server" {
  instance_type          = "t3.micro"
  ami                    = data.aws_ami.server_ami.id
  key_name               = aws_key_pair.learn_auth.id
  vpc_security_group_ids = [aws_security_group.learn_sg.id]
  subnet_id              = aws_subnet.learn_public_subnet.id
  user_data             = file("userdata.tpl")

  tags = {
    Name = "dev-node"
  }

  # Block to SSH connect to EC2 instance.
  # provisioner "local-exec" {
  #   command = templatefile("ssh-config.tpl", {
  #     hostname = self.public_ip
  #     user = "ubuntu"
  #     identityFile = "~/.ssh/<ssh-key-name>"
  #   })
  #   interpreter = ["sh", "-c"]
  # }
}
