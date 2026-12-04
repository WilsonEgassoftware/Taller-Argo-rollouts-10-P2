variable "azure_region" {
  description = "Región de Azure donde se desplegarán los recursos de TechUStart"
  type        = string
  default     = "eastus"
}

variable "tamano_vm" {
  description = "Tamaño de la Máquina Virtual Linux (capa gratuita/económica)"
  type        = string
  default     = "Standard_B1s"
}
