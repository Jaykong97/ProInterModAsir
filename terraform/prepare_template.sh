#!/usr/bin/env bash
# Plantilla para cloud-init de Ubuntu 24.04 en Proxmox.
# Ejecutar UNA SOLA VEZ en la shell del nodo Proxmox.

set -euo pipefail

TEMPLATE_ID=9000
TEMPLATE_NAME="ubuntu-2404-template"
STORAGE="local-zfs"   # Debe coincidir con datastore_id de terraform/main.tf
IMAGE="noble-server-cloudimg-amd64.img"
URL="https://cloud-images.ubuntu.com/noble/current/${IMAGE}"

echo "[*] Descargando imagen cloud..."
wget -q --show-progress -O "${IMAGE}" "${URL}"

echo "[*] Instalando qemu-guest-agent en la imagen..."
apt-get install -y libguestfs-tools >/dev/null
virt-customize -a "${IMAGE}" \
  --install qemu-guest-agent \
  --run-command "systemctl enable qemu-guest-agent"

echo "[*] Creando la VM plantilla ${TEMPLATE_ID}..."
qm create "${TEMPLATE_ID}" \
  --name "${TEMPLATE_NAME}" \
  --memory 2048 --cores 2 \
  --net0 virtio,bridge=vmbr0

qm importdisk "${TEMPLATE_ID}" "${IMAGE}" "${STORAGE}"

qm set "${TEMPLATE_ID}" \
  --scsihw virtio-scsi-pci \
  --scsi0 "${STORAGE}:vm-${TEMPLATE_ID}-disk-0" \
  --ide2 "${STORAGE}:cloudinit" \
  --boot order=scsi0 \
  --serial0 socket --vga serial0 \
  --agent enabled=1

qm template "${TEMPLATE_ID}"

echo "[+] Plantilla '${TEMPLATE_NAME}' creada con ID ${TEMPLATE_ID}."
