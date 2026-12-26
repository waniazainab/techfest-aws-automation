variable "aws_region" {
  description = "AWS region where everything is created"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "Server size (free-tier friendly)"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.instance_type)
    error_message = "Use only t2.micro or t3.micro to keep the cost low."
  }
}

variable "server_count" {
  description = "Number of web servers"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2 && var.server_count <= 4
    error_message = "Use between 2 and 4 servers."
  }
}

variable "key_name" {
  description = "Name of the existing EC2 key pair"
  type        = string
  default     = "techfest-key"
}

variable "my_ip" {
  description = "My public IP in CIDR form, for example 1.2.3.4/32"
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip, 0))
    error_message = "my_ip must look like 1.2.3.4/32."
  }
}
