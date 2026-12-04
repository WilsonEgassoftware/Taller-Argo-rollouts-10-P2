# 1. Bloque de Configuración de Terraform (Bloqueo de versiones del proveedor)
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# 2. Proveedor (Provider)
provider "azurerm" {
  features {}
}

# 3. Grupo de Recursos
resource "azurerm_resource_group" "rg_techustart" {
  name     = "rg-techustart-dev"
  location = var.azure_region

  tags = {
    Ambiente = "Desarrollo"
    Empresa  = "TechUStart"
  }
}

# 4. Red Básica: Red Virtual, Subred e IP Pública
resource "azurerm_virtual_network" "vnet_techustart" {
  name                = "vnet-techustart-dev"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name
}

resource "azurerm_subnet" "subnet_techustart" {
  name                 = "snet-techustart-web"
  resource_group_name  = azurerm_resource_group.rg_techustart.name
  virtual_network_name = azurerm_virtual_network.vnet_techustart.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip_techustart" {
  name                = "pip-techustart-web"
  resource_group_name = azurerm_resource_group.rg_techustart.name
  location            = azurerm_resource_group.rg_techustart.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 5. Grupo de Seguridad de Red (NSG - Únicamente puerto 80 HTTP entrante)
resource "azurerm_network_security_group" "nsg_techustart" {
  name                = "nsg-techustart-http"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  security_rule {
    name                       = "AllowHTTPInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 6. Interfaz de Red (NIC) y asociación de NSG
resource "azurerm_network_interface" "nic_techustart" {
  name                = "nic-techustart-vm"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet_techustart.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip_techustart.id
  }
}

resource "azurerm_network_interface_security_group_association" "nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic_techustart.id
  network_security_group_id = azurerm_network_security_group.nsg_techustart.id
}

# 7. Máquina Virtual Linux (Ubuntu Server + SSH + Custom Data Apache en Base64)
resource "azurerm_linux_virtual_machine" "vm_techustart" {
  name                = "vm-techustart-web"
  resource_group_name = azurerm_resource_group.rg_techustart.name
  location            = azurerm_resource_group.rg_techustart.location
  size                = var.tamano_vm
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.nic_techustart.id,
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # Script Bash codificado en Base64 para instalar y levantar Apache automáticamente
  custom_data = base64encode(<<-EOF
              #!/bin/bash
              sudo apt update && sudo apt install apache2 -y
              sudo systemctl enable apache2
              sudo systemctl start apache2
              echo "<h1>Servidor Web TechUStart desplegado con Terraform</h1>" | sudo tee /var/www/html/index.html
              EOF
  )
}

# 8. Output: Imprimir la IP pública asignada en la terminal
output "ip_publica_vm" {
  description = "Dirección IP pública asignada a la máquina virtual web de TechUStart"
  value       = azurerm_public_ip.pip_techustart.ip_address
}
