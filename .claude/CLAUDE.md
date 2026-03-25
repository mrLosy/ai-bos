# AI Business Operating System (AI-BOS)

## Project Overview

AI-BOS — автономная система управления бизнесом на базе искусственного интеллекта.

**Цель:** $1B valuation через 18-24 месяца
**Stack:** Next.js (frontend), FastAPI (backend), PostgreSQL + Supabase (data), LangGraph (AI agents)

---

## Architecture

### AI Agents (C-Level Suite)
| Agent | Responsibility | Stack |
|-------|---------------|-------|
| AI CEO | Стратегические решения, Reinforcement Learning | LangGraph, RLlib |
| AI CFO | Финансы, forecasting, NPV/IRR оптимизация | Prophet, LSTM, FastAPI |
| AI CMO | Маркетинг, A/B тестирование, бюджет | LangGraph, NLP |
| AI COO | Операционная эффективность | FastAPI, PostgreSQL |
| AI CTO | Техническая архитектура | LangGraph, various |

### Technical Layers
```
┌─────────────────────────────────────────────────────────────┐
│  Frontend (Next.js, React, TypeScript)                      │
├─────────────────────────────────────────────────────────────┤
│  API Gateway (FastAPI)                                      │
├─────────────────────────────────────────────────────────────┤
│  AI Layer (LangGraph, OpenAI, Anthropic)                    │
│  ├── AI CEO Agent                                           │
│  ├── AI CFO Agent                                           │
│  ├── AI CMO Agent                                           │
│  └── AI COO Agent                                           │
├─────────────────────────────────────────────────────────────┤
│  Business Logic (FastAPI, Python)                           │
├─────────────────────────────────────────────────────────────┤
│  Data Layer (Supabase/PostgreSQL, Redis)                    │
└─────────────────────────────────────────────────────────────┘
```

---

## Tech Stack

### Frontend
- **Framework:** Next.js 14+ (App Router)
- **Language:** TypeScript
- **Styling:** Tailwind CSS
- **State:** Zustand / React Query
- **UI:** shadcn/ui или аналог

### Backend
- **Framework:** FastAPI
- **Language:** Python 3.11+
- **API:** REST + WebSocket для real-time
- **Docs:** OpenAPI 3.x, auto-generated

### Database
- **Primary:** PostgreSQL (via Supabase)
- **Cache:** Redis
- **Queue:** Celery + Redis/RabbitMQ

### AI/ML
- **Agents:** LangGraph
- **LLM:** OpenAI GPT-4, Anthropic Claude
- **Forecasting:** Prophet, ARIMA, LSTM
- **RL:** RLlib (Ray)

### Integrations
- **Banking:** Тинькофф API, Сбербанк API
- **Marketing:** Яндекс Direct API, VK Ads API
- **Analytics:** Яндекс Метрика
- **Auth:** Supabase Auth

### DevOps
- **Container:** Docker, Docker Compose
- **Orchestration:** Kubernetes
- **Cloud:** AWS/GCP (в будущем)

---

## Project Structure

```
ai-bos/
├── frontend/              # Next.js frontend
│   ├── app/               # App Router
│   ├── components/        # React components
│   ├── lib/               # Utils, hooks
│   └── types/             # TypeScript types
├── backend/               # FastAPI backend
│   ├── app/
│   │   ├── api/           # API routes
│   │   ├── agents/        # LangGraph agents
│   │   ├── core/          # Business logic
│   │   ├── models/        # Pydantic models
│   │   └── services/      # External integrations
│   ├── tests/
│   └── alembic/           # Migrations
├── shared/                # Shared types, constants
├── docs/                  # Documentation
└── .claude/               # ECC configuration
    ├── CLAUDE.md          # This file
    ├── TOKEN_OPTIMIZATION.md  # Model selection strategy
    ├── rules/             # Coding rules
    ├── agents/            # Agent definitions
    └── skills/            # Skill definitions
```

---

## Key Integrations

### Banking APIs
- **Тинькофф Бизнес API:** выписки, платежи, баланс
- **Сбербанк API:** аналогичный функционал
- **Features:** авто-категоризация транзакций, cash flow прогноз

### Marketing APIs
- **Яндекс Direct API:** управление кампаниями, статистика
- **VK Ads API:** рекламные кампании, аудитории
- **Features:** авто-оптимизация бюджета, A/B тесты

### AI Providers
- **OpenAI:** GPT-4 для генерации контента, анализа
- **Anthropic:** Claude для reasoning задач
- **Local models:** для sensitive данных

---

## AI CFO Agent

Основные функции:
- **Cash Flow Forecasting:** прогнозирование движения средств
- **Budget Optimization:** оптимизация расходов
- **Investment Analysis:** ROI, IRR, NPV расчёты
- **Financial Reporting:** авто-отчёты
- **Bank Integration:** синхронизация с Тинькофф/Сбер

### Workflow
```
Bank APIs → Data Normalization → Analysis → Forecasting → Reports → UI
                ↓
         AI Insights (LangGraph)
```

---

## AI CMO Agent

Основные функции:
- **Campaign Management:** автоматизация Яндекс Direct, VK Ads
- **Budget Optimization:** RL-based распределение бюджета
- **Content Generation:** генерация объявлений
- **Analytics:** отслеживание ROI по каналам
- **A/B Testing:** автоматизация тестов

---

## Development Conventions

### API Design
- **Versioning:** `/api/v1/...`
- **Format:** JSON, consistent error responses
- **Auth:** JWT via Supabase
- **Docs:** OpenAPI автоматически

### Database
- **Migrations:** Alembic
- **Models:** SQLAlchemy + Pydantic
- **Patterns:** Repository pattern

### Code Style
- **Python:** Black, isort, ruff
- **TypeScript:** ESLint, Prettier
- **Types:** Strict mode обязателен

### Git Workflow
- **Main:** `main` (защищена)
- **Features:** `feat/HOU-XX-description`
- **Commits:** Conventional commits
- **PR:** обязательный code review

---

## Environment Variables

```bash
# Database
DATABASE_URL=postgresql://...
SUPABASE_URL=
SUPABASE_KEY=

# AI APIs
OPENAI_API_KEY=
ANTHROPIC_API_KEY=

# Bank APIs
TINKOFF_TOKEN=
SBERBANK_TOKEN=

# Marketing APIs
YANDEX_DIRECT_TOKEN=
VK_ADS_TOKEN=

# App
SECRET_KEY=
DEBUG=false
```

---

## Getting Started

```bash
# Clone
git clone https://github.com/Skotinus-wdev/ai-bos.git
cd ai-bos

# Backend
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload

# Frontend
cd frontend
npm install
npm run dev
```

---

## Linear Project

- **Workspace:** house-scrap
- **Epic:** HOU-21
- **Tasks:** HOU-22 to HOU-27 (6 фаз)

---

## ECC Integration

### Rules
- `.claude/rules/common.md` — общие правила Python
- `.claude/rules/python-backend.md` — FastAPI + LangGraph паттерны
- `.claude/rules/ai-agents.md` — паттерны AI агентов

### Agents
- `code-reviewer` — Code review для Python/TypeScript
- `security-reviewer` — Security scanning

### Skills
- `security-review` — Сканирование на уязвимости
- `python-patterns` — Проверка паттернов Python

### Useful Commands

```bash
# Run security scan
/skill security-review backend/

# Check Python patterns
/skill python-patterns check

# Format code
/skill python-patterns fix
```

---

*Everything Claude Code v2 — updated 2026-03-25*
