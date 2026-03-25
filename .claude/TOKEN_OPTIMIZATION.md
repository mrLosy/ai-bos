# Token Optimization — AI-BOS

## Overview

Strategy for selecting the right Claude model based on task complexity.
Goal: ~60% token cost savings by using Haiku for simple tasks.

## Model Selection Rules

### Simple → Haiku 4.5 (~75% cheaper than Sonnet)

Use for:
- Fix typo, update README, add comment
- Rename variable, fix lint, format code
- Simple status checks and queries
- AI COO operational status tasks
- Classification/routing in LangGraph (intent detection)

### Standard → Sonnet 4.6 (default)

Use for:
- Implement feature, add FastAPI endpoint
- Fix bug, update business logic
- Add tests, integrate external service
- AI CFO financial analysis
- AI CMO campaign optimization

### Complex → Opus 4.5 (deeper reasoning, higher cost)

Use for:
- Design architecture (new AI agent, new service layer)
- AI CEO strategic decisions
- Complex financial forecasting algorithms
- Security audit of critical code
- Multi-step reasoning across many files

## AI-BOS Agent Model Mapping

| Task | Model | Rationale |
|------|-------|-----------|
| Intent classification | Haiku 4.5 | Simple routing, high frequency |
| AI COO status reports | Haiku 4.5 | Structured, deterministic |
| AI CFO cash flow analysis | Sonnet 4.6 | Needs financial reasoning |
| AI CMO campaign optimization | Sonnet 4.6 | ML + NLP reasoning |
| AI CEO strategic planning | Opus 4.5 | Deep multi-step reasoning |
| Security code review | Sonnet 4.6 | Pattern recognition + reasoning |
| Architecture decisions | Opus 4.5 | Complex trade-off analysis |

## Expected Savings

| Task Type | % of Work | Model | Cost Factor |
|-----------|-----------|-------|-------------|
| Simple ops | ~40% | Haiku | 0.25x |
| Standard dev | ~50% | Sonnet | 1.0x |
| Complex arch | ~10% | Opus | 3.0x |
| **Blended** | | | **~0.65x** |

## Usage in Code

When building LangGraph graphs, select models explicitly:

```python
from langchain_anthropic import ChatAnthropic

# For simple routing/classification nodes
haiku = ChatAnthropic(model="claude-haiku-4-5", max_tokens=500)

# For standard analysis nodes
sonnet = ChatAnthropic(model="claude-sonnet-4-6", max_tokens=2000)

# For complex strategic decision nodes
opus = ChatAnthropic(model="claude-opus-4-5", max_tokens=4000)
```

## Monitoring

Track actual usage in application logs:
```python
logger.info(
    "LLM call: model=%s tokens_in=%d tokens_out=%d node=%s",
    model_name, usage.input_tokens, usage.output_tokens, node_name
)
```
