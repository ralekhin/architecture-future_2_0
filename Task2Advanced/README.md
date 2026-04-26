# Задание 2. Интеграция с CI/CD и удалённым хранением состояния

## Обзор

- Terraform-код конфигурирует виртуальную машину через переиспользуемый модуль.
- **Состояние хранится удалённо** в Yandex Object Storage (S3-совместимое). Локальные файлы `.tfstate` не генерируются и
  внесены в `.gitignore`.
- CI/CD реализован на GitHub Actions с разделением на `plan` (автоматический по PR) и `apply` (ручной с выбором
  окружения).
- Все секреты вынесены в переменные окружения GitHub, изолированы по средам.

## Обеспечение безопасности

- **Изоляция окружений**: dev, stage, prod имеют независимые наборы секретов и могут иметь разные разрешения у
  сервисного аккаунта.
- **Минимальные привилегии**: для `pr-environment` можно создать отдельный сервисный аккаунт с правами
  `storage.viewer` + `compute.viewer`, чтобы планы не могли вносить изменения.
- **Никаких секретов в коде**: все чувствительные переменные передаются через `TF_VAR_*` и `AWS_*` переменные окружения,
  которые подставляются из GitHub Secrets.
- **Защита применения**: для prod можно настроить обязательное одобрение (Required reviewers) в settings окружения.

## Настройка среды и секретов в GitHub

### Создать четыре окружения:

- `pr-environment` – для планов в PR (роль с ограниченными правами: чтение состояния, plan).

- `dev`, `stage`, `prod` – для применения в соответствующих контурах.

### Для каждого окружения задайть environment secrets:

| Секрет                | 	Назначение                                                          |
|-----------------------|----------------------------------------------------------------------|
| TF_BACKEND_ACCESS_KEY | access_key статического ключа сервисного аккаунта для Object Storage |
| TF_BACKEND_SECRET_KEY | secret_key того же ключа                                             |
| YC_TOKEN              | OAuth-токен Yandex Cloud (или IAM-токен)                             |
| YC_CLOUD_ID           | ID облака                                                            |
| YC_FOLDER_ID          | ID каталога                                                          |
| SUBNET_ID             | ID подсети                                                           |
| SSH_PUBLIC_KEY_PATH   | Путь к публичному SSH-ключу (например, ~/.ssh/id_rsa.pub)            |

## Подготовка Object Storage (Yandex Cloud)

```bash
# 1. Создать сервисный аккаунт
yc iam service-account create --name terraform-sa

# 2. Назначить роли storage.admin и compute.admin (или editor)
yc resource-manager folder add-access-binding <folder-id> \
  --role storage.admin --subject serviceAccount:<sa-id>
yc resource-manager folder add-access-binding <folder-id> \
  --role compute.admin --subject serviceAccount:<sa-id>

# 3. Создать статический ключ доступа и сохранить access_key/secret_key
yc iam access-key create --service-account-name terraform-sa

# 4. Создать бакет для хранения состояния
yc storage bucket create --name tfstate-bucket-future
```

Полученные ключи подставить в GitHub Secrets для каждого окружения.

## CI/CD

### 1. Terraform Plan (автоматический)

- Триггер: Pull Request в ветку `main`.
- Использует окружение `pr-environment` с его набором секретов.

#### Шаги:

1. `actions/checkout` – клонирует код.
2. `hashicorp/setup-terraform` – устанавливает Terraform.
3. `terraform init` – подключается к S3-бэкенду, используя `AWS_ACCESS_KEY_ID` и `AWS_SECRET_ACCESS_KEY` из секретов.
4. `terraform validate` – проверяет синтаксис.
5. `terraform plan` – создаёт план с переменными из секретов и сохраняет его в файл tfplan.
6. `upload-artifact` – загружает tfplan как артефакт сборки.

### 2. Terraform Apply (ручной)

- Триггер: ручной запуск (workflow_dispatch) с выбором среды (dev/stage/prod).
- Использует окружение, выбранное пользователем, и подтягивает соответствующие секреты.

#### Шаги:

1. Клонирует репозиторий.
2. Устанавливает Terraform.
3. Скачивает артефакт с планом (tfplan, который был создан в Plan-пайплайне).
4. `terraform init` с ключами Object Storage из секретов выбранного окружения.
5. `terraform apply -auto-approve tfplan` – применяет ранее утверждённый план.

Использование ранее созданного плана гарантирует, что в `apply` попадёт ровно тот набор изменений, который был
проревьюирован в PR, без расхождений.


