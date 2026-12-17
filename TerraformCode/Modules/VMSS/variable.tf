
variable "vmss_name" {
  type = string
}

variable "rg_name" {
  type = string
}

variable "location" {
  type = string
}

variable "vm_size" {
  type    = string
  
}

variable "instances" {
  type    = number
  
}

variable "subnet_id" {
  type = string
}

variable "lb_backend_pool_id" {
  type = string
}

variable "key_vault_id" {
  
}

variable "vmss-username" {
  
}

variable "vmss-password" {
  
}
