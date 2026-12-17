variable "resource_group_name" {
  default = "DevopsProj-Dev-RG"
}

variable "location-name" {
  default = "South India"
}

variable "vm_username" {
  type = string
  
}

variable "vm_password" {
  type = string
  sensitive = true
}

variable "sql_username" {
  type = string
  
}

variable "sql_password" {
  type = string
  sensitive = true
}

variable "vmss_username" {
  type = string
  
}

variable "vmss_password" {
  type = string
  sensitive = true
}

# variable "connstring" {
#   type = string
#   sensitive = true
# }

# variable "vmss-username" {
#   type = string
#   default = ""
# }

# variable "vmss-password" {
#  type = string
#  default = "value"
# }