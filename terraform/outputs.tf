output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "frontend_url" {
  value = "https://${azurerm_static_web_app.frontend_swa.default_host_name}"
}

output "frontend_deployment_token" {
  value     = azurerm_static_web_app.frontend_swa.api_key
  sensitive = true
}

output "backend_url" {
  value = "https://${azurerm_linux_web_app.backend_app.default_hostname}"
}

output "sql_server_fqdn" {
  value = azurerm_mssql_server.sql_server.fully_qualified_domain_name
}

output "database_name" {
  value = azurerm_mssql_database.db.name
}

output "backend_webapp_name" {
  value = azurerm_linux_web_app.backend_app.name
}