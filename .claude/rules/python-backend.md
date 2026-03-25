---
globs: ["backend/**/*.py", "*.py"]
---

# Python Backend Rules — FastAPI & LangGraph

## Code Style

- **PEP 8** — следовать стандарту оформления кода Python
- **Black** — форматирование кода, line length 88 символов
- **isort** — сортировка импортов
- **Type hints** — обязательная типизация всех функций и методов

## Импорты

```python
# ✅ Правильно: группировка импортов
# 1. Стандартная библиотека
import asyncio
from typing import Optional, List

# 2. Сторонние библиотеки
from fastapi import FastAPI, HTTPException
from aiogram import Bot, Dispatcher
import aiohttp

# 3. Локальные модули
from src.parsers.base import BaseParser
from src.config import Settings
```

## FastAPI Patterns

### Структура эндпоинта

```python
from fastapi import APIRouter, Depends, HTTPException, status
from typing import List

router = APIRouter(prefix="/api/v1/parsers", tags=["parsers"])

@router.get("/organizations", response_model=List[OrganizationResponse])
async def get_organizations(
    city: str,
    category: str,
    limit: int = 50,
    parser_service: ParserService = Depends(get_parser_service),
) -> List[OrganizationResponse]:
    """Получить список организаций по городу и категории."""
    try:
        organizations = await parser_service.fetch_organizations(
            city=city, category=category, limit=limit
        )
        return organizations
    except ParserError as e:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Parser error: {str(e)}"
        )
```

### Dependency Injection

```python
from functools import lru_cache

@lru_cache()
def get_settings() -> Settings:
    return Settings()

async def get_parser_service(
    settings: Settings = Depends(get_settings),
) -> ParserService:
    return ParserService(
        twogis_api_key=settings.TWOGIS_API_KEY,
        yandex_api_key=settings.YANDEX_API_KEY,
    )
```

## aiogram Patterns

### Handler структура

```python
from aiogram import Router, types, F
from aiogram.filters import Command

router = Router(name="parsers")

@router.message(Command("parse"))
async def cmd_parse(message: types.Message, parser_service: ParserService):
    """Обработчик команды /parse."""
    args = message.text.split()[1:]
    if len(args) < 2:
        await message.answer(
            "Использование: /parse <city> <category>"
        )
        return
    
    city, category = args[0], args[1]
    
    # Отправляем статус typing
    await message.bot.send_chat_action(
        chat_id=message.chat.id, 
        action="typing"
    )
    
    try:
        results = await parser_service.fetch_organizations(city, category)
        csv_file = await export_to_csv(results)
        await message.answer_document(
            document=types.FSInputFile(csv_file),
            caption=f"Найдено {len(results)} организаций"
        )
    except Exception as e:
        logger.error(f"Parse error: {e}")
        await message.answer(f"Ошибка: {str(e)}")
```

## Async Patterns

### aiohttp сессии

```python
import aiohttp
from contextlib import asynccontextmanager

class BaseParser:
    def __init__(self, api_key: str):
        self.api_key = api_key
        self._session: Optional[aiohttp.ClientSession] = None
    
    async def _get_session(self) -> aiohttp.ClientSession:
        if self._session is None or self._session.closed:
            self._session = aiohttp.ClientSession(
                headers={"Authorization": f"Bearer {self.api_key}"},
                timeout=aiohttp.ClientTimeout(total=30)
            )
        return self._session
    
    async def close(self):
        if self._session and not self._session.closed:
            await self._session.close()
```

### Rate Limiting

```python
import asyncio
from typing import Callable, Any
import time

class RateLimiter:
    def __init__(self, max_requests: int = 5, window_seconds: int = 1):
        self.max_requests = max_requests
        self.window_seconds = window_seconds
        self.requests: List[float] = []
    
    async def acquire(self):
        now = time.time()
        # Очищаем старые запросы
        self.requests = [
            req_time for req_time in self.requests 
            if now - req_time < self.window_seconds
        ]
        
        if len(self.requests) >= self.max_requests:
            sleep_time = self.window_seconds - (now - self.requests[0])
            if sleep_time > 0:
                await asyncio.sleep(sleep_time)
        
        self.requests.append(time.time())
```

## Error Handling

```python
from typing import Optional
import logging

logger = logging.getLogger(__name__)

class ParserError(Exception):
    """Базовое исключение для парсеров."""
    pass

class APIError(ParserError):
    """Ошибка API."""
    def __init__(self, message: str, status_code: Optional[int] = None):
        super().__init__(message)
        self.status_code = status_code

async def safe_api_call(func: Callable, *args, **kwargs) -> Any:
    """Обёртка для безопасных API вызовов."""
    try:
        return await func(*args, **kwargs)
    except aiohttp.ClientError as e:
        logger.error(f"Network error: {e}")
        raise APIError(f"Network error: {e}")
    except Exception as e:
        logger.error(f"Unexpected error: {e}")
        raise ParserError(f"Unexpected error: {e}")
```

## Configuration

```python
from pydantic_settings import BaseSettings
from functools import lru_cache

class Settings(BaseSettings):
    """Настройки приложения."""
    # API Keys
    TWOGIS_API_KEY: str
    YANDEX_API_KEY: str
    TELEGRAM_BOT_TOKEN: str
    
    # App settings
    DEBUG: bool = False
    LOG_LEVEL: str = "INFO"
    MAX_CONCURRENT_REQUESTS: int = 5
    
    # Rate limiting
    REQUESTS_PER_SECOND: float = 5.0
    
    class Config:
        env_file = ".env"
        case_sensitive = True

@lru_cache()
def get_settings() -> Settings:
    return Settings()
```

## Testing

```python
import pytest
from httpx import AsyncClient
from pytest_asyncio import fixture

@fixture
async def client():
    from src.main import app
    async with AsyncClient(app=app, base_url="http://test") as client:
        yield client

@pytest.mark.asyncio
async def test_get_organizations(client: AsyncClient):
    response = await client.get(
        "/api/v1/parsers/organizations",
        params={"city": "Москва", "category": "шиномонтаж"}
    )
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
```

## НИКОГДА

- Не использовать `requests` в async коде — только `aiohttp`
- Не блокировать event loop синхронными операциями
- Не хардкодить API ключи — только через env vars
- Не игнорировать exceptions — всегда логировать
- Не делать глобальных сессий aiohttp без управления lifecycle
