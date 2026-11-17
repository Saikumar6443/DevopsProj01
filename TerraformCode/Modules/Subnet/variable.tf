variable "subnet-name" {
  
}

variable "subnetcidr" {
type = list
}

variable "rg-name" {
  
}

variable "vnet-name" {
  
}

variable "associate_nsg" {
  type = bool
  default = false
}

variable "nsgid" {
  
}