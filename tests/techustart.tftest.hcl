# =============================================================================
# Pruebas automatizadas SIN conexión a Azure (proveedor simulado / mock)
# Ejecutar con: terraform test -verbose
# =============================================================================

mock_provider "azurerm" {}

run "variables_por_defecto" {
  command = plan

  assert {
    condition     = azurerm_resource_group.rg.location == "westus3"
    error_message = "La región por defecto debe ser westus3."
  }

  assert {
    condition     = azurerm_container_group.web.container[0].cpu == 0.5 && azurerm_container_group.web.container[0].memory == 1
    error_message = "Los recursos por defecto deben ser 0.5 CPU y 1 GB de memoria."
  }
}

run "apache_y_solo_puerto_80" {
  command = plan

  assert {
    condition     = azurerm_container_group.web.os_type == "Linux"
    error_message = "El contenedor debe ser Linux."
  }

  assert {
    condition     = azurerm_container_group.web.ip_address_type == "Public"
    error_message = "Debe tener IP pública."
  }

  assert {
    condition     = azurerm_container_group.web.container[0].image == "docker.io/library/httpd:2.4"
    error_message = "Debe usar la imagen oficial de Apache fijada a la versión 2.4."
  }

  assert {
    condition     = length(azurerm_container_group.web.exposed_port) == 1
    error_message = "Solo debe exponerse un puerto."
  }

  assert {
    condition = alltrue([
      for p in azurerm_container_group.web.exposed_port :
      p.port == 80 && p.protocol == "TCP"
    ])
    error_message = "El único puerto expuesto debe ser TCP 80."
  }
}

run "variables_personalizadas" {
  command = plan

  variables {
    azure_region = "centralus"
    recursos_contenedor = {
      cpu    = 1
      memory = 1.5
    }
  }

  assert {
    condition     = azurerm_resource_group.rg.location == "centralus"
    error_message = "La región no tomó el valor de la variable."
  }

  assert {
    condition     = azurerm_container_group.web.container[0].cpu == 1 && azurerm_container_group.web.container[0].memory == 1.5
    error_message = "Los recursos del contenedor no tomaron los valores de la variable."
  }
}

run "apply_simulado_con_output" {
  command = apply

  override_resource {
    target = azurerm_container_group.web
    values = {
      ip_address = "20.115.42.10"
    }
  }

  assert {
    condition     = output.ip_publica == "20.115.42.10"
    error_message = "El output debe mostrar la IP pública."
  }

  assert {
    condition     = output.url_web == "http://20.115.42.10"
    error_message = "El output url_web debe construirse con la IP pública."
  }
}
