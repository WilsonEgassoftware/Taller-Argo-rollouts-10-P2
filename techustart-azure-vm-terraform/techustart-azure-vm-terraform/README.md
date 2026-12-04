# Infraestructura como Código (IaC) - TechUStart (Azure VM + Apache)

Este proyecto automatiza el despliegue seguro de un servidor web Linux en Microsoft Azure utilizando **Terraform**, cumpliendo con el bloqueo de versiones del proveedor (`~> 3.0`) para garantizar estabilidad frente a actualizaciones externas.

## Estructura del Proyecto

- `variables.tf`: Define las variables `azure_region` (`eastus`) y `tamano_vm` (`Standard_B1s`).
- `main.tf`: Contiene la configuración del proveedor, grupo de recursos, red virtual, subred, IP pública, reglas de seguridad (puerto 80), interfaz de red, máquina virtual Ubuntu con `custom_data` en Base64 (Apache2) y salida de IP pública.
- `.gitignore`: Evita subir archivos de estado (`.tfstate`) y binarios locales (`.terraform/`) al repositorio.

## Prerrequisitos para la ejecución

1. Tener instalado **Terraform** y **Azure CLI** (`az`).
2. Iniciar sesión en Azure:
   ```bash
   az login
   ```
3. Contar con una llave pública SSH en `~/.ssh/id_rsa.pub` (si no existe, generarla con `ssh-keygen -t rsa -b 4096`).

## Comandos de Despliegue

```bash
# 1. Inicializar Terraform y descargar el proveedor azurerm (~> 3.0)
terraform init

# 2. Validar la sintaxis y el plan de ejecución
terraform validate
terraform plan

# 3. Aplicar los cambios y crear la infraestructura
terraform apply -auto-approve

# 4. Destruir la infraestructura al finalizar las pruebas (para evitar costos)
terraform destroy -auto-approve
```
