variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "cores" {
  description = "Количество vCPU"
  type        = number
}

variable "memory" {
  description = "Объём оперативной памяти (ГБ)"
  type        = number
}

variable "disk_size" {
  description = "Размер загрузочного диска (ГБ)"
  type        = number
}

variable "disk_type" {
  description = "Тип диска"
  type        = string
  default     = "network-ssd"
}

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
  default     = "ru-central1-a"
}

variable "subnet_id" {
  description = "Идентификатор подсети, к которой будет подключена ВМ"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Путь к SSH-публичному ключу на локальной машине"
  type        = string
}

variable "image_family" {
  description = "Семейство образа ОС"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "platform_id" {
  description = "Идентификатор платформы"
  type        = string
  default     = "standard-v2"
}