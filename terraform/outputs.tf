output "vm_ips" {
  description = "Direcciones IP de las VMs desplegadas"
  value = {
    for name, vm in proxmox_virtual_environment_vm.asir_vm :
    name => "${var.network_prefix}.${local.vms[name].ip}"
  }
}