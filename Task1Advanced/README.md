# Задание 1. Модульная инфраструктура для нескольких сред

Переиспользуемый модуль `vm` создаёт виртуальную машину с загрузочным диском в Yandex Cloud.

## Параметры модуля

| Параметр            | Тип    | По умолчанию    | Описание                    |
|---------------------|--------|-----------------|-----------------------------|
| vm_name             | string | –               | Имя ВМ                      |
| cores               | number | –               | Количество vCPU             |
| memory              | number | –               | Объём RAM (ГБ)              |
| disk_size           | number | –               | Размер диска (ГБ)           |
| disk_type           | string | network-ssd     | Тип диска                   |
| zone                | string | ru-central1-a   | Зона доступности            |
| subnet_id           | string | –               | ID подсети                  |
| ssh_public_key_path | string | –               | Путь к SSH-публичному ключу |
| image_family        | string | ubuntu-2204-lts | Семейство образа            |
| platform_id         | string | standard-v2     | Платформа ВМ                |

## Выходные значения

- `instance_id` – ID ВМ.
- `instance_name` – Имя ВМ.
- `external_ip` – Внешний IP-адрес.
- `internal_ip` – Внутренний IP-адрес.
- `disk_id` – ID загрузочного диска.

## Подготовка окружения

1. Установить [Terraform](https://developer.hashicorp.com/terraform/downloads)
   и [Yandex Cloud CLI](https://cloud.yandex.ru/docs/cli/quickstart).
2. Настроить профиль YC CLI: `yc init`.
3. Создать сеть и подсеть.
4. Сгенерировать SSH-ключ, если его нет: `ssh-keygen -t rsa -b 2048`.
5. Определить переменные `yc_token`, `yc_cloud_id`, `yc_folder_id`:

```bash
   export TF_VAR_yc_token="ваш_oauth_токен"
   export TF_VAR_yc_cloud_id="b1g63e2fltlcti5hjucf"
   export TF_VAR_yc_folder_id="b1g6v5q9rdsufm6s48g0"
```

## Запуск для конкретного окружения

Перейти в папку нужного окружения, например `envs/dev`, и выполнить:

```bash
   terraform init
   terraform plan -var-file=terraform.tfvars
   terraform apply -var-file=terraform.tfvars
```
