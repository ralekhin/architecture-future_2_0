variable "yc_token" {
  description = "OAuth-токен Yandex Cloud"
  type        = string
  sensitive   = true
}
variable "yc_cloud_id" { type = string }
variable "yc_folder_id" { type = string }
variable "yc_zone" { default = "ru-central1-a" }
variable "vm_name" { type = string }
variable "cores" { type = number }
variable "memory" { type = number }
variable "disk_size" { type = number }
variable "disk_type" { default = "network-ssd" }
variable "subnet_id" { type = string }
variable "ssh_public_key_path" { type = string }
variable "image_family" { default = "ubuntu-2204-lts" }
variable "platform_id" { default = "standard-v2" }