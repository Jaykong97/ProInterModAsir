variable "proxmox_api_url" {
  description = "Endpoint de la API de Proxmox"
  type        = string
}

variable "proxmox_api_token_id" {
  description = "ID del token de API (formato: usuario@realm!nombre)"
  type        = string
}

variable "proxmox_api_token_secret" {
  description = "Secreto del token de API"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Nodo Proxmox donde se crearán las VMs"
  type        = string
  default     = "pve"
}

variable "template_id" {
  description = "ID de la plantilla cloud-init a clonar"
  type        = number
  default     = 9000
}

variable "ssh_public_key" {
  description = "Clave pública SSH inyectada vía cloud-init"
  type        = string
}

variable "network_gateway" {
  description = "Puerta de enlace de la red del laboratorio"
  type        = string
  default     = "192.168.1.1"
}

variable "network_prefix" {
  description = "Prefijo de red de las VMs (el último octeto se define en locals.vms)"
  type        = string
  default     = "192.168.1"
}