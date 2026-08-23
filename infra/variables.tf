variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "ap-south-1"
}

variable "aws_profile" {
  description = "Named AWS CLI profile Terraform should use (leave null to use env vars/default profile)"
  type        = string
  default     = null
}

variable "project_name" {
  description = "Prefix used for naming all resources"
  type        = string
  default     = "order-service-demo"
}

variable "github_org" {
  description = "GitHub org/user that owns the repo (for OIDC trust policy)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repo name (for OIDC trust policy)"
  type        = string
}

variable "github_branch" {
  description = "Branch allowed to assume the deploy role"
  type        = string
  default     = "main"
}

variable "lambda_jar_path" {
  description = "Path to the built Lambda fat jar"
  type        = string
  default     = "../lambda-deploy-trigger/target/lambda-deploy-trigger.jar"
}

variable "instance_type" {
  description = "EC2 instance type for the demo deployment target"
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name for SSH access (leave null to disable SSH)"
  type        = string
  default     = null
}

variable "ssh_ingress_cidr" {
  description = "CIDR allowed to SSH into the EC2 instance"
  type        = string
  default     = "0.0.0.0/0"
}
