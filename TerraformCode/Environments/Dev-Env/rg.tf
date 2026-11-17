module "resourceGroup" {
  source   = "../../Modules/RG"
  rg-name  = var.resource_group_name
  loc-name = var.location-name
  tags = {
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }

}

module "resourceGroup02" {
  source = "../../Modules/RG"
  rg-name = "RG-DEV-10"
  loc-name = "Central India"
  


  tags = {
    Environment = "Dev2"
    ManagedBy   = "Terraform"
  }

 
}

module "newrg" {
   source = "../../Modules/RG"
  rg-name = "Goal-RG"
  loc-name = "eastus"
}

# module "RGS" {
#   source = "../../Modules/RG"
#   for_each = toset(["VFS","Ahold-delhaise", "BOLT", "Digiscan"])
  

#   rg-name = "${each.key}-RG"
#   loc-name = "East US"

# }









