# =============================================================================
# main.tf - Servidor web Apache en Azure Container Instances (TechUStart)
# Alternativa ligera a la VM Linux (evita restricciones SkuNotAvailable)
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Configuración de Terraform: bloqueo de versiones
#    "~> 4.0" permite actualizaciones 4.x pero bloquea saltos a 5.0.
# -----------------------------------------------------------------------------
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# -----------------------------------------------------------------------------
# 2. Proveedor de Azure
#    El ID de suscripción se lee de la variable de entorno ARM_SUBSCRIPTION_ID.
#    Se registra Microsoft.ContainerInstance por si la suscripción es nueva.
# -----------------------------------------------------------------------------
provider "azurerm" {
  features {}
  resource_providers_to_register = ["Microsoft.ContainerInstance"]
}

# -----------------------------------------------------------------------------
# 3. Grupo de Recursos
# -----------------------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = "rg-techustart-dev"
  location = var.azure_region

  tags = {
    proyecto = "TechUStart"
    entorno  = "desarrollo"
  }
}

# -----------------------------------------------------------------------------
# 4. Contenedor Linux con Apache (imagen oficial fijada a 2.4)
#    - Incluye IP pública (no requiere VNet, Subred, NIC, IP ni NSG aparte)
#    - Expone ÚNICAMENTE el puerto 80 (HTTP)
#    - Versión de imagen fijada (2.4) para evitar rupturas por actualizaciones
# -----------------------------------------------------------------------------
resource "azurerm_container_group" "web" {
  name                = "aci-techustart-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  ip_address_type     = "Public"

  exposed_port = [
    {
      port     = 80
      protocol = "TCP"
    }
  ]

  container {
    name   = "apache"
    image  = "docker.io/library/httpd:2.4"
    cpu    = var.recursos_contenedor.cpu
    memory = var.recursos_contenedor.memory

    ports {
      port     = 80
      protocol = "TCP"
    }
  }

  tags = {
    proyecto = "TechUStart"
    entorno  = "desarrollo"
  }
}

# -----------------------------------------------------------------------------
# 5. Outputs: IP pública y URL del servidor web
# -----------------------------------------------------------------------------
output "ip_publica" {
  description = "Dirección IP pública asignada al servidor Apache"
  value       = azurerm_container_group.web.ip_address
}

output "url_web" {
  description = "URL HTTP para comprobar Apache en el navegador"
  value       = "http://${azurerm_container_group.web.ip_address}"
}
