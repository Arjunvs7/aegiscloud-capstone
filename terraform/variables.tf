variable "vpc_cidr" {
  description = "CIDR block for AegisCloud VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zone" {
  description = "AWS Availability Zone"
  type        = string
  default     = "eu-north-1b"
}

variable "public_subnet_cidr" {
  type    = string
  default = "10.20.1.0/24"
}

variable "app_subnet_cidr" {
  type    = string
  default = "10.20.11.0/24"
}

variable "database_subnet_cidr" {
  type    = string
  default = "10.20.21.0/24"
}
