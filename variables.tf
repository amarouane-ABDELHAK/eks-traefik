variable "aws_region" {
    default = "us-west-2"
  
}

variable "prefix" {
    default = "ibm"
  
}

variable "cluster_name" {
    default = "geospatial-studio"
  
}

variable "kubernetes_version" {
  default = "1.35"
}

variable "vpc_id" {
  default = "vpc-0cc89f7fe93ad6646"
}
variable "subnet_ids" {
  type = list(string)
  default = ["subnet-01006ed0be80c007e", "subnet-06759fb3b34c90896"]
}
