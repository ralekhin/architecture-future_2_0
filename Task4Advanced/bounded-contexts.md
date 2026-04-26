```mermaid
graph TB
    %% Стили для контекстов
    classDef boundaryFintech fill:#E6F3FF,stroke:#4682B4,stroke-width:3px,color:#000
    classDef boundaryClinics fill:#E6FFE6,stroke:#2E8B57,stroke-width:3px,color:#000
    classDef boundaryAI fill:#FFE6E6,stroke:#B22222,stroke-width:3px,color:#000
    classDef boundaryHR fill:#FFF3E0,stroke:#FF8C00,stroke-width:3px,color:#000
    classDef boundaryAnalytics fill:#F3E5F5,stroke:#8A2BE2,stroke-width:3px,color:#000
    classDef domainEntity fill:#FFFFFF,stroke:#000,stroke-width:1px,color:#000
    classDef bus fill:#FFE4B5,stroke:#DAA520,stroke-width:2px,color:#000
    classDef external fill:#D3D3D3,stroke:#A9A9A9,stroke-width:2px,color:#000

    %% Контекст «Финансы и кредиты»
    subgraph FintechBoundary["Ограниченный контекст: Финансы и кредиты"]
        direction TB
        CreditAgreement["КредитныйДоговор"]:::domainEntity
        Account["СчётКлиента"]:::domainEntity
        FintechApp["Финтех-приложения (Java/Golang)"]:::domainEntity
        FintechDB["Финтех БД"]:::domainEntity
    end
    class FintechBoundary boundaryFintech

    %% Контекст «Клинический менеджмент»
    subgraph ClinicsBoundary["Ограниченный контекст: Клинический менеджмент"]
        direction TB
        Patient["Пациент"]:::domainEntity
        Visit["Визит"]:::domainEntity
        ClinicsApp["Клинические сервисы (Java/Kotlin)"]:::domainEntity
        ClinicsDB["Клиническая БД"]:::domainEntity
    end
    class ClinicsBoundary boundaryClinics

    %% Контекст «ИИ-диагностика»
    subgraph AIBoundary["Ограниченный контекст: ИИ-диагностика"]
        direction TB
        Study["Исследование"]:::domainEntity
        AIApp["ИИ-сервисы (Python/MLflow)"]:::domainEntity
        AIDB["Хранилище ИИ (MinIO/S3 + PostgreSQL)"]:::domainEntity
    end
    class AIBoundary boundaryAI

    %% Контекст «Управление персоналом и инвентаризацией»
    subgraph HRBoundary["Ограниченный контекст: HR и инвентаризация"]
        direction TB
        Employee["Сотрудник"]:::domainEntity
        InventoryItem["Инвентарь"]:::domainEntity
        HRApp["HR/Инвентаризация-приложения (SaaS/Odoo)"]:::domainEntity
        HRDB["HR БД"]:::domainEntity
    end
    class HRBoundary boundaryHR

    %% Контекст «Аналитика и витрины»
    subgraph AnalyticsBoundary["Ограниченный контекст: Аналитика и витрины"]
        direction TB
        Lakehouse["Data Lakehouse (Delta Lake + Spark)"]:::domainEntity
        Governance["Data Governance (Atlas/Collibra)"]:::domainEntity
        Portal["Портал самообслуживания (React/Node.js)"]:::domainEntity
    end
    class AnalyticsBoundary boundaryAnalytics

    %% Внешние системы
    ExtFin["Платёжные партнёры"]:::external
    MedEq["Медицинское оборудование"]:::external
    HL7["HL7/FHIR шина"]:::external

    %% Шина событий
    EventBus["Центральная событийная шина (Kafka)"]:::bus

    %% Потоки событий между контекстами
    FintechApp -->|"публикует события (КредитВыдан, ПлатёжЗачислен)"| EventBus
    ClinicsApp -->|"публикует события (ПациентЗарегистрирован, ВизитЗапланирован)"| EventBus
    AIApp -->|"публикует события (ИсследованиеНазначено, ИИ-РезультатПолучен)"| EventBus
    HRApp -->|"публикует события (СотрудникНанят, ИнвентарьДобавлен)"| EventBus
    EventBus -->|"подписывается на события"| Lakehouse

    %% Реактивные подписки между доменами через шину
    EventBus -->|"подписывается (КредитВыдан → проверка лимита)"| FintechApp
    EventBus -->|"подписывается (ВизитЗавершён → выставить счёт)"| ClinicsApp
    EventBus -->|"подписывается (ИИ-РезультатПолучен → обновить визит)"| AIApp
    EventBus -->|"подписывается (СотрудникУволен → списать инвентарь)"| HRApp

    %% Логические зависимости между контекстами (не через шину)
    ClinicsApp -.->|"запрос финансовой истории пациента"| FintechApp
    ClinicsApp -.->|"направление на ИИ-диагностику"| AIApp
    AIApp -.->|"возврат мета-результатов (без медицинских данных)"| ClinicsApp
    FintechApp -.->|"информация о пациенте для оплаты"| ClinicsApp

    %% Внешние интеграции
    FintechApp -->|"ISO 20022"| ExtFin
    AIApp -->|"DICOM"| MedEq
    ClinicsApp -->|"HL7/FHIR"| HL7
```