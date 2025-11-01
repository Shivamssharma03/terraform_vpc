provider "aws" {
  region = var.region

}

resource "aws_key_pair" "example" {
  key_name   = var.key_name # Replace with your desired key name
  public_key = file(var.public_key_path)  # Replace with the path to your public key file
}

resource "aws_vpc" "my-vpc" {
    cidr_block = var.cidr
   
   tags = {
     Name = lacaaso
   }
 }

resource "aws_subnet" "subnet1" {
    vpc_id = aws_vpc.my-vpc.id   
    cidr_block = "10.0.1.0/24"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "igs" {
    vpc_id = aws_vpc.my-vpc.id
  
}
resource "aws_route_table" "RT" {
    vpc_id = aws_vpc.my-vpc.id


    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igs.id
    }
  
}


resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.RT.id
}


resource "aws_security_group" "websg" {
    name = "web-sec"
    vpc_id = aws_vpc.my-vpc.id


    ingress {
        description = "HTTP from VPC"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
  }


    ingress {
        description = "SSH"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        description = "SSH"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "websec"
    }
  
}


resource "aws_instance" "server" {
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name      = aws_key_pair.example.key_name
  vpc_security_group_ids = [aws_security_group.websg.id]
  subnet_id              = aws_subnet.subnet1.id
  
  tags = {
    Name = "rolmess"
  }
  connection {
    type        = "ssh"
    user        = "ubuntu"  # Replace with the appropriate username for your EC2 instance
    private_key = file(var.private_key_path)  # Replace with the path to your private key
    host        = self.public_ip
  }

  # File provisioner to copy a file from local to the remote EC2 instance
  provisioner "file" {
    source      = "app.py"  # Replace with the path to your local file
    destination = "/home/ubuntu/app.py"  # Replace with the path on the remote instance
  }

  provisioner "remote-exec" {
    inline = [
      "echo 'Hello from the remote instance'",
      "sudo apt update -y",  # Update package lists (for ubuntu)
      "sudo apt-get install -y python3-pip",  # Example package installation
      "cd /home/ubuntu",
      "sudo pip3 install flask",
      "sudo python3 app.py &",
    ]
  }
}