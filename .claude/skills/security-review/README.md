# Security Review Skill

## Description

Scans AI-BOS code for common security vulnerabilities, with special attention to financial data handling and LLM agent security.

## Usage

```bash
/skill security-review [path]
```

## What's Checked

1. **Hardcoded Secrets** — API keys (OpenAI, Anthropic, Tinkoff, Sberbank, Yandex, VK)
2. **Dangerous Functions** — eval, exec, os.system with shell=True
3. **SQL Injection** — string concatenation in SQL queries
4. **Path Traversal** — unsafe file path handling
5. **SSRF** — unvalidated URLs in HTTP requests
6. **Financial Data in Logs** — account numbers, amounts in log statements
7. **Prompt Injection** — user data passed directly to LLM prompts

## Fix Recommendations

### Secrets
```python
# BAD
OPENAI_KEY = "sk-proj-abc123"

# GOOD
OPENAI_KEY = os.getenv("OPENAI_API_KEY")
```

### SQL Injection
```python
# BAD
await db.execute(f"SELECT * FROM users WHERE id = {user_id}")

# GOOD
await db.execute(text("SELECT * FROM users WHERE id = :id"), {"id": user_id})
```

### Financial Data in Logs
```python
# BAD
logger.info("Account: %s, Balance: %s", account_num, balance)

# GOOD
logger.info("Account: ***%s processed", account_num[-4:])
```
