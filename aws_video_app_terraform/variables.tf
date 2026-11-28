variable "aws_region" {
  description = "AWS region used by this architecture."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  type    = string
  default = "video-platform"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_a_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "public_subnet_b_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "app_subnet_a_cidr" {
  type    = string
  default = "10.0.11.0/24"
}

variable "app_subnet_b_cidr" {
  type    = string
  default = "10.0.12.0/24"
}

variable "db_subnet_a_cidr" {
  type    = string
  default = "10.0.21.0/24"
}

variable "db_subnet_b_cidr" {
  type    = string
  default = "10.0.22.0/24"
}

variable "instance_type" {
  description = "Choose an instance type eligible for your account's Free Tier, if applicable."
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name. Leave empty to use Session Manager instead of SSH."
  type        = string
  default     = ""
}

variable "ssh_allowed_cidr" {
  description = "Your public IP in CIDR notation, e.g. 203.0.113.10/32. Empty disables SSH ingress."
  type        = string
  default     = ""
}

variable "db_name" {
  type    = string
  default = "videodb"
}

variable "db_username" {
  type    = string
  default = "dbadmin"
}

variable "db_password" {
  description = "Set this using TF_VAR_db_password or a secrets manager; do not commit it."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "Check current Free Tier eligibility for your AWS account and region."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN in ap-south-1 for HTTPS on the ALB. Leave empty for HTTP testing."
  type        = string
  default     = ""
}

variable "app_port" {
  type    = number
  default = 80
}
