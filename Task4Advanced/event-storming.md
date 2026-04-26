```mermaid
graph TD
    classDef event fill:#FFA500,stroke:#CC8400,stroke-width:2px,color:#000
    classDef command fill:#4169E1,stroke:#2E4A9C,stroke-width:2px,color:#fff
    classDef actor fill:#FFD700,stroke:#CCB000,stroke-width:2px,color:#000
    classDef aggregate fill:#FFFACD,stroke:#DAA520,stroke-width:2px,color:#000
    classDef policy fill:#9370DB,stroke:#6A4F9B,stroke-width:2px,color:#fff
    classDef readmodel fill:#32CD32,stroke:#228B22,stroke-width:2px,color:#000
    classDef hotspot fill:#DC143C,stroke:#A40E2E,stroke-width:2px,color:#fff
    classDef external fill:#D3D3D3,stroke:#A9A9A9,stroke-width:2px,color:#000

    Doctor["Врач"]:::actor
    Patient["Пациент"]:::actor
    FinMgr["Финансовый менеджер"]:::actor
    HRSpec["HR-специалист"]:::actor

    MedDevice["Медицинское оборудование (DICOM)"]:::external

    CmdRegister["Зарегистрировать пациента"]:::command
    CmdScheduleVisit["Назначить визит"]:::command
    CmdSendAI["Отправить на ИИ-диагностику"]:::command
    CmdReceiveAI["Получить результат ИИ"]:::command
    CmdInvoice["Выставить счёт"]:::command
    CmdHire["Принять сотрудника"]:::command
    CmdFire["Уволить сотрудника"]:::command
    CmdWriteOffInventory["Списать инвентарь"]:::command

    EvtPatientReg["ПациентЗарегистрирован"]:::event
    EvtVisitSched["ВизитЗапланирован"]:::event
    EvtStudyAssigned["ИсследованиеНазначено"]:::event
    EvtAIResult["ИИ-РезультатПолучен"]:::event
    EvtInvoiceCreated["СчётВыставлен"]:::event
    EvtPaymentRcvd["ПлатёжЗачислен"]:::event
    EvtEmployeeHired["СотрудникНанят"]:::event
    EvtEmployeeFired["СотрудникУволен"]:::event

    AggrPatient["Пациент"]:::aggregate
    AggrVisit["Визит"]:::aggregate
    AggrStudy["Исследование"]:::aggregate
    AggrCredit["КредитныйДоговор"]:::aggregate
    AggrEmployee["Сотрудник"]:::aggregate
    AggrInventory["Инвентарь"]:::aggregate

    PolAutoInvoice["Авто-выставление счёта при завершении визита"]:::policy
    PolPaymentCheck["Проверить лимит при поступлении платежа"]:::policy
    PolFireInventory["Списать инвентарь при увольнении"]:::policy

    ReadClinicLoad["Дашборд загрузки клиник"]:::readmodel
    ReadCreditReport["Отчёт по кредитам"]:::readmodel
    ReadEmployees["Список активных сотрудников"]:::readmodel

    HotDICOM["Интеграция DICOM: формат и задержка"]:::hotspot
    HotBalance["Согласованность баланса при параллельных платежах"]:::hotspot

    Doctor -->|инициирует| CmdRegister
    CmdRegister -->|создаёт| AggrPatient
    AggrPatient -->|публикует| EvtPatientReg

    Doctor -->|инициирует| CmdScheduleVisit
    CmdScheduleVisit -->|создаёт| AggrVisit
    AggrVisit -->|публикует| EvtVisitSched

    Doctor -->|инициирует| CmdSendAI
    CmdSendAI -->|создаёт| AggrStudy
    AggrStudy -->|публикует| EvtStudyAssigned

    MedDevice -->|отправляет результат| CmdReceiveAI
    CmdReceiveAI -->|обновляет| AggrStudy
    AggrStudy -->|публикует| EvtAIResult

    EvtVisitSched -->|запускает политику| PolAutoInvoice
    PolAutoInvoice -->|вызывает| CmdInvoice
    CmdInvoice -->|изменяет| AggrCredit
    AggrCredit -->|публикует| EvtInvoiceCreated

    FinMgr -->|инициирует вручную| CmdInvoice

    EvtInvoiceCreated -->|"инициирует (после оплаты)"| EvtPaymentRcvd
    EvtPaymentRcvd -->|запускает политику| PolPaymentCheck
    PolPaymentCheck -->|обновляет| AggrCredit

    HRSpec -->|инициирует| CmdHire
    CmdHire -->|создаёт| AggrEmployee
    AggrEmployee -->|публикует| EvtEmployeeHired

    HRSpec -->|инициирует| CmdFire
    CmdFire -->|обновляет| AggrEmployee
    AggrEmployee -->|публикует| EvtEmployeeFired
    EvtEmployeeFired -->|запускает политику| PolFireInventory
    PolFireInventory -->|вызывает| CmdWriteOffInventory
    CmdWriteOffInventory -->|изменяет| AggrInventory

    EvtVisitSched -.->|обновляет| ReadClinicLoad
    EvtInvoiceCreated -.->|обновляет| ReadCreditReport
    EvtEmployeeHired -.->|обновляет| ReadEmployees
    EvtEmployeeFired -.->|обновляет| ReadEmployees

    EvtStudyAssigned -.->|вызывает вопрос| HotDICOM
    EvtPaymentRcvd -.->|вызывает вопрос| HotBalance
```