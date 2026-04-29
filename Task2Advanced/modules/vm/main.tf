data "yandex_compute_image" "image" {
  family = var.image_family
}

resource "yandex_compute_disk" "disk" {
  name     = "${var.vm_name}-disk"
  type     = var.disk_type
  zone     = var.zone
  image_id = data.yandex_compute_image.image.image_id
  size     = var.disk_size
}

resource "yandex_compute_instance" "instance" {
  name        = var.vm_name
  zone        = var.zone
  platform_id = var.platform_id

  resources {
    cores  = var.cores
    memory = var.memory
  }

  boot_disk {
    disk_id = yandex_compute_disk.disk.id
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
  }
}