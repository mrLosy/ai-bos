---
globs: ["**/*.py"]
---

# Common Rules — All Python Code

## Code Quality

### Type Hints — обязательны

```python
from typing import Optional, List, Dict, Any, Callable

# ✅ Правильно
def process_data(
    items: List[Dict[str, Any]],
    callback: Optional[Callable[[Any], None]] = None
) -> Dict[str, int]:
    ...

# ❌ Запрещено
def process_data(items, callback=None):
    ...
```

### Docstrings

```python
from typing import List

async def fetch_financial_data(
    account_id: str,
    date_from: str,
    date_to: str,
) -> List[Transaction]:
    """Получить финансовые транзакции из банковского API.

    Args:
        account_id: Идентификатор счёта
        date_from: Начало периода (YYYY-MM-DD)
        date_to: Конец периода (YYYY-MM-DD)

    Returns:
        Список транзакций за указанный период

    Raises:
        BankAPIError: При ошибке банковского API
        RateLimitError: При превышении лимита запросов
    """
    ...
```

### Logging

```python
import logging

logger = logging.getLogger(__name__)

# ✅ Правильно
logger.info("Fetching transactions: account=***%s period=%s..%s", account_id[-4:], date_from, date_to)
logger.warning("Rate limit approaching: %d requests left", remaining)
logger.error("Bank API request failed: %s", error, exc_info=True)

# ❌ Запрещено
print(f"Fetching for account {account_id}")  # print в production коде
logger.info("Account: %s", account_id)  # полный номер счёта в логах
```

## Error Handling

### Custom Exceptions

```python
class AppError(Exception):
    """Базовое исключение приложения."""
    pass

class APIError(AppError):
    """Ошибка внешнего API."""
    def __init__(self, message: str, status_code: Optional[int] = None):
        super().__init__(message)
        self.status_code = status_code

class ValidationError(AppError):
    """Ошибка валидации данных."""
    pass

class RateLimitError(AppError):
    """Превышен лимит запросов."""
    pass

class BankAPIError(APIError):
    """Ошибка банковского API."""
    pass
```

### Try/Except Patterns

```python
# ✅ Правильно: конкретные исключения
try:
    response = await session.get(url)
    data = await response.json()
except aiohttp.ClientError as e:
    logger.error("Network error: %s", e)
    raise APIError(f"Network error: {e}")
except json.JSONDecodeError as e:
    logger.error("Invalid JSON response: %s", e)
    raise APIError("Invalid response format")

# ❌ Запрещено: голый except
try:
    ...
except:  # Ловит KeyboardInterrupt, SystemExit!
    ...
```

## Configuration & Secrets

### Environment Variables

```python
from pydantic_settings import BaseSettings
from pydantic import ConfigDict

class Settings(BaseSettings):
    """Все настройки из environment variables."""
    model_config = ConfigDict(env_file=".env", env_file_encoding="utf-8")

    # Database
    DATABASE_URL: str
    SUPABASE_URL: str
    SUPABASE_KEY: str

    # AI APIs
    OPENAI_API_KEY: str
    ANTHROPIC_API_KEY: str

    # Bank APIs
    TINKOFF_TOKEN: str
    SBERBANK_TOKEN: str

    # Marketing APIs
    YANDEX_DIRECT_TOKEN: str
    VK_ADS_TOKEN: str

    # App
    SECRET_KEY: str
    DEBUG: bool = False
    LOG_LEVEL: str = "INFO"
```

### НИКОГДА не коммитить секреты

```python
# ❌ Запрещено в любом виде:
TINKOFF_TOKEN = "t.xxxxxxxxxxxxxxxxxxxxxxxx"  # НИКОГДА!
```

## Async Patterns

### Proper Async Context

```python
# ✅ Правильно: контекстный менеджер
async with aiohttp.ClientSession() as session:
    async with session.get(url, timeout=aiohttp.ClientTimeout(total=30)) as response:
        return await response.json()

# ❌ Запрещено: забыт session.close()
session = aiohttp.ClientSession()
response = await session.get(url)  # Утечка ресурсов!
```

### Background Tasks

```python
from asyncio import create_task

class TaskManager:
    def __init__(self):
        self._tasks: set = set()

    def spawn(self, coro):
        """Запустить фоновую задачу."""
        task = create_task(coro)
        self._tasks.add(task)
        task.add_done_callback(self._tasks.discard)
        return task
```

## Testing

### Fixtures

```python
import pytest
from unittest.mock import AsyncMock, MagicMock

@pytest.fixture
def mock_bank_api():
    api = MagicMock()
    api.get_transactions = AsyncMock(return_value=[
        Transaction(id="tx1", amount=1000.0, description="Test")
    ])
    return api

@pytest.fixture
def settings():
    return Settings(
        DATABASE_URL="postgresql+asyncpg://test:test@localhost/test",
        OPENAI_API_KEY="sk-test",
        ANTHROPIC_API_KEY="sk-ant-test",
        TINKOFF_TOKEN="t.test",
        SBERBANK_TOKEN="test",
        YANDEX_DIRECT_TOKEN="test",
        VK_ADS_TOKEN="test",
        SECRET_KEY="test-secret",
        SUPABASE_URL="https://test.supabase.co",
        SUPABASE_KEY="test",
    )
```

### Async Tests

```python
import pytest

@pytest.mark.asyncio
async def test_financial_service(mock_bank_api, settings):
    service = FinancialService(bank_api=mock_bank_api)

    result = await service.get_cash_flow("2024-01-01", "2024-01-31")

    assert result.total_income > 0
    assert result.total_expense >= 0
    mock_bank_api.get_transactions.assert_called_once()
```

## Git Conventions

### Commit Messages

```
feat: add Tinkoff bank API integration
fix: handle empty transaction response correctly
docs: update API usage examples
refactor: extract base bank client class
test: add tests for cash flow forecasting
chore: update dependencies
```

### Pre-commit Checks

```bash
# Запускать перед коммитом:
ruff check backend/ tests/
ruff format backend/ tests/
mypy backend/
pytest tests/
```

## НИКОГДА

- Не использовать `print()` в production коде
- Не оставлять `breakpoint()` или `import pdb; pdb.set_trace()`
- Не игнорировать exceptions — всегда логировать
- Не использовать mutable default arguments
- Не делать длинных функций (>50 строк) без веской причины
- Не импортировать через `from module import *`
- Не логировать полные номера счетов или финансовые данные
