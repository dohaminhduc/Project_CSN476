variable "project_name" {
  type        = string
  description = "The prefix for all created resources"
  default     = "studentproject"
}

variable "location" {
  type        = string
  description = "The Azure region to deploy to"
  default     = "East Asia" # You can change this to Southeast Asia or any preferred region
}

variable "sql_admin_username" {
  type        = string
  description = "The administrator username for the SQL Server"
  default     = "sqladmin"
}

variable "sql_admin_password" {
  type        = string
  description = "The administrator password for the SQL Server"
  sensitive   = true
}

variable "docker_image" {
  type        = string
  description = "The Docker image for the backend (e.g., ghcr.io/username/backend:latest)"
  default     = "ghcr.io/yourgithubusername/yourbackend:latest" # Update this in CI/CD later
}

variable "docker_registry_server_url" {
  type        = string
  description = "The URL for the container registry (default GHCR)"
  default     = "https://ghcr.io"
}

variable "docker_registry_server_username" {
  type        = string
  description = "Username for the container registry"
  sensitive   = true
}

variable "docker_registry_server_password" {
  type        = string
  description = "Password/PAT for the container registry"
  sensitive   = true
}
