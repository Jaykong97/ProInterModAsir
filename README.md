# Proyecto Intermodular ASIR — Automatización de despliegues con Ansible

Diseño e implementación de un entorno de Infraestructura como Código (IaC) que
despliega de forma automatizada y reproducible una arquitectura multi-servidor
sobre Proxmox, usando Terraform para el aprovisionamiento de las máquinas
virtuales y Ansible para la configuración de los servicios.

## Arquitectura

| Host             | Rol                     | Servicios                              |
| ---------------- | ----------------------- | -------------------------------------- |
| `asir-web`       | Servidor web            | Nginx + PHP-FPM                        |
| `asir-db`        | Base de datos           | MariaDB                                |
| `asir-monitoring`| Monitorización          | Prometheus + Grafana + Node Exporter   |

Todas las máquinas reciben además los roles `common` (base del sistema),
`security` (hardening y cortafuegos) y `monitoring` (Node Exporter).

## Tecnologías

- **Terraform** — aprovisionamiento de las VMs a partir de una plantilla cloud-init.
- **Proxmox VE** — hipervisor del laboratorio.
- **Ansible** — gestión de configuración y orquestación (agentless, vía SSH).
- **Ansible Vault** — cifrado de credenciales y secretos.
- **Ubuntu Server 24.04 LTS** — sistema operativo base.
- **Prometheus + Grafana** — pila de monitorización.

## Estructura del repositorio

    .
    ├── terraform/          # Aprovisionamiento de la infraestructura
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   ├── terraform.tfvars   (no versionado, ver terraform.tfvars.example)
    │   └── prepare_template.sh
    └── ansible/            # Configuración de los servicios
        ├── ansible.cfg
        ├── requirements.yml
        ├── ini.yml
        ├── inventory/
        ├── group_vars/
        │   └── all/
        │       ├── vars.yml
        │       └── vault.yml   (cifrado)
        └── roles/
            ├── common/
            ├── security/
            ├── web/
            ├── db/
            ├── monitoring/
            ├── prometheus/
            └── grafana/

## Roles de Ansible

| Rol          | Aplica a    | Función                                                       |
| ------------ | ----------- | ------------------------------------------------------------- |
| `common`     | todos       | Actualización de paquetes, usuarios, zona horaria y NTP      |
| `security`   | todos       | UFW, Fail2ban, hardening SSH                                  |
| `monitoring` | todos       | Node Exporter (métricas para Prometheus)                      |
| `web`        | web         | Nginx + PHP-FPM                                               |
| `db`         | db          | MariaDB con securización inicial                              |
| `prometheus` | monitoring  | Servidor Prometheus                                           |
| `grafana`    | monitoring  | Servidor Grafana                                              |

## Accesos tras el despliegue

| Servicio    | URL                             | Credenciales                       |
| ----------- | ------------------------------- | ---------------------------------- |
| Web         | http://192.168.1.210            | —                                  |
| Prometheus  | http://192.168.1.212:9090       | —                                  |
| Grafana     | http://192.168.1.212:3000       | admin / (contraseña en el Vault)   |
| Node Exporter | http://192.168.1.21X:9100     | —                                  |

## Puesta en marcha

Consulta `how_to_run.txt` para el procedimiento completo de despliegue.