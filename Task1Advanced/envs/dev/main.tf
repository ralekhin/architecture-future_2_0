terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.95"
    }
  }
}

provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = var.yc_zone
}

module "vm" {
  source = "../../modules/vm"

  providers = {
    yandex = yandex
  }

  vm_name             = var.vm_name
  cores               = var.cores
  memory              = var.memory
  disk_size           = var.disk_size
  disk_type           = var.disk_type
  zone                = var.yc_zone
  subnet_id           = var.subnet_id
  ssh_public_key_path = var.ssh_public_key_path
  image_family        = var.image_family
  platform_id         = var.platform_id
}