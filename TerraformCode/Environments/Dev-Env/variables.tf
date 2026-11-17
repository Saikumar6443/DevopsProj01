variable "resource_group_name" {
  default = "DevopsProj-Dev-RG"
}

variable "location-name" {
  default = "South India"
}

variable "vm_username" {
  type = string
  default = "xx"
}

variable "vm_password" {
  type = string
  default = "xx"
}

variable "sql_username" {
  type = string
  default = "xx"
}

variable "sql_password" {
  type = string
  default = "xx"
}

variable "vmss-username" {
  type = string
  default = "xx"
}

variable "vmss-password" {
  type = string
  default = "xx"
}

variable "connstring" {
  type = string
  default = "xx"
}



# variable "vmss-username" {
#   type = string
#   default = ""
# }

# variable "vmss-password" {
#  type = string
#  default = "value"
# }