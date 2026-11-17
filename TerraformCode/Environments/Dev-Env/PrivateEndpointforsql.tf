module "Private-endpoint" {
  source       = "../../Modules/PrivateEndpoint"
  rg-name      = module.resourceGroup.ResourceGroup-name
  rg-location  = module.resourceGroup.ResourceGroup-location
  subnet_id    = module.privatesubnet.subnetId
  sqlserver-id = module.azuresql-server.mssqlserverid
  dnszoneid    = [module.Dns-zone.private-dns-zone-id]
}