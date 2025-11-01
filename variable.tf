variable "region" {
    description = "region of the aws deployemnt"
    type = string
  
}

variable "cidr" {
    description = "cidr block of the vpc"
    type = string
  
}
variable "key_name" {
    description = "name of the key pair on aws"
    type = string
  
}

variable "public_key_path" {
  description = "Path to your local SSH public key file"
  type        = string
}


variable "ami" {
  description = "AMI of the project"
  type = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  
}

variable "private_key_path" {
  description = "Path to your local SSH private key file"
  type        = string
}
