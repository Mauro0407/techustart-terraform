# =============================================================================
# variables.tf - Variables de entrada del proyecto TechUStart
# =============================================================================

variable "azure_region" {
  description = "Región de Azure permitida por la suscripción (Azure for Students)"
  type        = string
  default     = "westus3"
}

variable "recursos_contenedor" {
  description = "CPU y memoria (GB) asignados al servidor web"
  type = object({
    cpu    = number
    memory = number
  })
  default = {
    cpu    = 0.5
    memory = 1
  }
}
