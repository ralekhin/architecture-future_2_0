output "instance_id" {
  description = "Идентификатор созданной ВМ"
  value       = yandex_compute_instance.instance.id
}

output "instance_name" {
  description = "Имя ВМ"
  value       = yandex_compute_instance.instance.name
}

output "external_ip" {
  description = "Внешний IP-адрес ВМ"
  value       = yandex_compute_instance.instance.network_interface.0.nat_ip_address
}

output "internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = yandex_compute_instance.instance.network_interface.0.ip_address
}

output "disk_id" {
  description = "Идентификатор загрузочного диска"
  value       = yandex_compute_disk.disk.id
}