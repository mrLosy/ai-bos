# Python Patterns Skill

## Description

Checks and auto-fixes Python code pattern compliance for AI-BOS backend.

## Usage

```bash
/skill python-patterns check   # Check for pattern violations
/skill python-patterns fix     # Auto-fix formatting
```

## What's Checked

### 1. Type Hints Coverage
All public functions must have:
- Typed parameters
- Return type annotation

### 2. No Print Statements
Use `logging` module instead of `print()`.

### 3. Proper Async Patterns
- `async def` for async functions
- `await` for async calls
- No blocking I/O in async context (`requests` → `aiohttp`/`httpx`)

### 4. Error Handling
- No bare `except:`
- Specific exception types
- Proper logging with `exc_info=True`

### 5. Docstrings
All public functions should have docstrings.

### 6. Security Basics
- No hardcoded tokens/keys
- No `print()` with sensitive data

## Auto-fix

The `fix` command runs:
- `ruff format` — code formatting
- `ruff check --fix` — auto-fixable lint issues (import sorting, etc.)
