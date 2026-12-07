terraform {
  required_version = ">= 1.5"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.95"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_api_url
  api_token = "${var.proxmox_api_token_id}=${var.proxmox_api_token_secret}"
  # Laboratorio con certificado autofirmado
  insecure  = true
  ssh {
    agent = true
  }
}

# Definición de los tres nodos del laboratorio
locals {
  vms = {
    web        = { id = 201, ip = 210, cores = 2, ram = 2048 }
    db         = { id = 202, ip = 211, cores = 2, ram = 3072 }
    monitoring = { id = 203, ip = 212, cores = 1, ram = 2048 }
  }
}

resource "proxmox_virtual_environment_vm" "asir_vm" {
  for_each  = local.vms
  name      = "asir-${each.key}"
  node_name = var.proxmox_node
  vm_id     = each.value.id

  clone {
    vm_id = var.template_id
    full  = true
  }

  agent { enabled = true }

  cpu {
    cores = each.value.cores
    type  = "x86-64-v2-AES"
  }

  memory { dedicated = each.value.ram }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    size         = 20
    file_format  = "raw"
}

  initialization {
    datastore_id = "local-zfs"

    ip_config {
      ipv4 {
        address = "${var.network_prefix}.${each.value.ip}/24"
        gateway = var.network_gateway
      }
    }

    user_account {
      username = "ansible"
      keys     = [var.ssh_public_key]
    }
  }
}