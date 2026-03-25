# Agent Orchestration

## Available Agents

Located in `.claude/agents/`:

| Agent | Purpose | When to Use |
|-------|---------|-------------|
| architect | System design for AI-BOS | API contracts, agent communication protocol, architectural decisions |
| code-reviewer | Python/TypeScript code review | After writing or modifying any code |
| security-reviewer | Security analysis | Before merging auth, external API, or financial data changes |

## Immediate Agent Usage

No user prompt needed:
1. Code just written/modified → Use **code-reviewer** agent
2. Architectural decision needed → Use **architect** agent
3. Security-sensitive code (auth, bank APIs, LLM tools) → Use **security-reviewer** agent

## Parallel Task Execution

ALWAYS use parallel Task execution for independent operations:

```markdown
# GOOD: Parallel execution
Launch 2 agents in parallel:
1. Agent 1: Code review of new FastAPI endpoint
2. Agent 2: Security review of bank API integration

# BAD: Sequential when unnecessary
First agent 1, then agent 2
```

## AI-BOS Specific Patterns

### For LangGraph agent code changes:
1. Run **code-reviewer** — checks agent patterns, state immutability
2. Run **security-reviewer** — checks for prompt injection, tool safety

### For FastAPI endpoint changes:
1. Run **code-reviewer** — checks validation, auth, response models
2. Run **security-reviewer** if endpoint handles financial data or auth

### For new integrations (Tinkoff, Yandex, etc.):
1. Run **architect** — validate integration contract design
2. Run **security-reviewer** — check credential handling, SSRF, data leakage
