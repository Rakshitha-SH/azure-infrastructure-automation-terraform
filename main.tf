terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.75"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "project_rg" {
     name     = "RG-TerraformProject"
  location = "Central India"
}

resource "azurerm_virtual_network" "project_vnet" {
  name                = "VNET-TerraformProject"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.project_rg.location
  resource_group_name = azurerm_resource_group.project_rg.name
}

resource "azurerm_subnet" "project_subnet" {
  name                 = "Subnet-Frontend"
  resource_group_name  = azurerm_resource_group.project_rg.name
  virtual_network_name = azurerm_virtual_network.project_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_security_group" "project_nsg" {
  name                = "NSG-TerraformProject"
  location            = azurerm_resource_group.project_rg.location
  resource_group_name = azurerm_resource_group.project_rg.name
}

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "AllowSSH"
  priority                    = 100
  direction                   = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "22"
  source_address_prefix        = "*"
  destination_address_prefix   = "*"
  resource_group_name          = azurerm_resource_group.project_rg.name
  network_security_group_name  = azurerm_network_security_group.project_nsg.name
}

resource "azurerm_public_ip" "project_pip" {
  name                = "PIP-TerraformProject"
  location            = azurerm_resource_group.project_rg.location
  resource_group_name = azurerm_resource_group.project_rg.name
  allocation_method   = "Static"
}

resource "azurerm_network_interface" "project_nic" {
  name                = "NIC-TerraformProject"
  location            = azurerm_resource_group.project_rg.location
  resource_group_name = azurerm_resource_group.project_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.project_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.project_pip.id
  }
}

resource "azurerm_subnet_network_security_group_association" "project_assoc" {
  subnet_id                 = azurerm_subnet.project_subnet.id
  network_security_group_id = azurerm_network_security_group.project_nsg.id
}


/*
resource "azurerm_linux_virtual_machine" "project_vm" {
  name                = "VM-TerraformProject"
  resource_group_name = azurerm_resource_group.project_rg.name
  location            = azurerm_resource_group.project_rg.location
  size                = "Standard_B1s"

  admin_username = "azureuser"

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.project_nic.id
  ]
   admin_ssh_key {
    username   = "azureuser"
    public_key = "ssh-rsa REPLACE_WITH_YOUR_PUBLIC_KEY"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
*/

