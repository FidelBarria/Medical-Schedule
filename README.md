# Medical Schedule

Aplicação Rails para agenda médica com pacientes, médicos, dashboard por perfil e fluxo de consultas.

## Banco de dados

O projeto agora está configurado para usar PostgreSQL.

Variáveis suportadas:

- `DB_HOST` default: `localhost`
- `DB_PORT` default: `5432`
- `DB_USERNAME` default: `postgres`
- `DB_PASSWORD`
- `DB_NAME_DEVELOPMENT` default: `medical_schedule_development`
- `DB_NAME_TEST` default: `medical_schedule_test`
- `DB_NAME_PRODUCTION` default: `medical_schedule_production`
- `DB_NAME_PRODUCTION_CACHE` default: `medical_schedule_production_cache`
- `DB_NAME_PRODUCTION_QUEUE` default: `medical_schedule_production_queue`
- `DB_NAME_PRODUCTION_CABLE` default: `medical_schedule_production_cable`

## Setup

1. Instale o PostgreSQL.
2. Crie um arquivo `.env` com base em `.env.example` e ajuste as credenciais do seu PostgreSQL.
3. Instale as gems:

```bash
bundle install
```

4. Crie e migre o banco:

```bash
bin/rails db:create
bin/rails db:migrate
```

5. Rode a aplicação:

```bash
bin/rails server
```
