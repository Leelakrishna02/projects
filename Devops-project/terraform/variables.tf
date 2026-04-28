variable "aws_region" {
  default = "ap-south-2"
}

variable "az" {
  default = "ap-south-2a"
}

variable "ami" {
  description = "ubuntu 22.04 LTS"
}

variable "key_name" {
  description = "EC2 key pair name"
}
