variable "region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "us-south-1"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc_name" {
  description = "The name of the VPC"
  type        = string
  default     = "minishop-vpc"
}

variable "public_subnet_cidr_block_1" {
  description = "The CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}


variable "public_subnet_cidr_block_2" {
  description = "The CIDR block for the public subnet"
  type        = string
  default     = "10.0.2.0/24"
}



variable "public_subnet_cidr_block_3" {
  description = "The CIDR block for the public subnet"
  type        = string
  default     = "10.0.3.0/24"
}



variable "private_subnet_cidr_block_1" {
  description = "The CIDR block for the private subnet"
  type        = string
  default     = "10.10.1.0/24"
}



variable "private_subnet_cidr_block_2" {
  description = "The CIDR block for the private subnet"
  type        = string
  default     = "10.10.2.0/24"
}


variable "private_subnet_cidr_block_3" {
  description = "The CIDR block for the private subnet"
  type        = string
  default     = "10.10.3.0/24"
}

