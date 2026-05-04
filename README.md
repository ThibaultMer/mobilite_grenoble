Mobilité Grenoble — streaming demo
Stack: Kafka (local), PySpark, dbt Core, Prefect, PostgreSQL (local)

mobilite_grenoble/
├── .env
├── .env.example
├── .envrc
├── .gitignore
├── .python-version
├── README.md
├── Makefile
│
├── src/
│   ├── kafka/
│   ├── spark/
│   │   └── jobs/
│   └── utils/
│
├── dbt/
│   ├── macros/
│   └── models/
│       ├── staging/
│       ├── intermediate/
│       └── marts/
│
├── orchestration/
│   ├── flows/
│   └── tasks/
│
├── tests/
│   ├── unit/
│   └── integration/
│
├── data/
│   ├── raw/
│   └── outputs/
│
├── infra/
├── notebooks/
└── .git/
