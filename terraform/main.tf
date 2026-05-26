# 1. Khai báo Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "${var.project_name}-rg"
  location = var.location
}

# 2. App Service Plan (Dùng Linux - Gói B1 phù hợp chạy Docker cho sinh viên)
resource "azurerm_service_plan" "app_plan" {
  name                = "${var.project_name}-sp-backend"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux"
  sku_name            = "B1" # Không dùng Premium! B1 là tối ưu nhất cho bài toán này
}

# 3. Web App cho Container (Chạy ASP.NET Core API) - Đã chuyển sang dùng GHCR để tiết kiệm tiền
resource "azurerm_linux_web_app" "backend_app" {
  name                = "${var.project_name}-backend-app" # Tên này sẽ render ra thành "studentproject-backend-app" khớp với CI/CD pipeline
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  service_plan_id     = azurerm_service_plan.app_plan.id

  site_config {
    always_on = false # Bắt buộc chọn false ở gói B1 để tiết kiệm tài nguyên
    application_stack {
      docker_image_name        = var.docker_image
      docker_registry_url      = var.docker_registry_server_url
      docker_registry_username = var.docker_registry_server_username
      docker_registry_password = var.docker_registry_server_password
    }
  }

  app_settings = {
    "ConnectionStrings__DefaultConnection" = "Server=tcp:${azurerm_mssql_server.sql_server.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.db.name};Persist Security Info=False;User ID=${var.sql_admin_username};Password=${var.sql_admin_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
    "WEBSITES_PORT"                        = "8080" # Định tuyến traffic vào đúng port 8080 của container .NET
  }
}

# 4. Azure SQL Server
resource "azurerm_mssql_server" "sql_server" {
  name                         = "${var.project_name}-sqlserver"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_username
  administrator_login_password = var.sql_admin_password
}

# 5. Azure SQL Database - Ép cứng về gói Basic (Tối đa 2GB, cực rẻ)
resource "azurerm_mssql_database" "db" {
  name           = "${var.project_name}-db"
  server_id      = azurerm_mssql_server.sql_server.id
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  license_type   = "LicenseIncluded"
  max_size_gb    = 2
  sku_name       = "Basic" # Tránh xa các gói S1, P1, vCore để bảo vệ credit sinh viên!
}

# 6. Cho phép các dịch vụ Azure (như App Service) truy cập vào SQL Server
resource "azurerm_mssql_firewall_rule" "allow_azure_services" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# 7. Azure Static Web App (Dành cho Frontend React.JS - HOÀN TOÀN MIỄN PHÍ)
resource "azurerm_static_web_app" "frontend_swa" {
  name                = "${var.project_name}-frontend-swa"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location # Đồng bộ khu vực East Asia
  sku_tier            = "Free"       # Gói Free 100% cho sinh viên
}