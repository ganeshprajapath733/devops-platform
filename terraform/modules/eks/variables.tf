variable "project" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}