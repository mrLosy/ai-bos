# Performance Optimization

## Model Selection Strategy

**Haiku 4.5** (90% of Sonnet capability, ~75% cost savings):
- Simple classification tasks in LangGraph nodes
- Lightweight agents with frequent invocation
- Pair programming and code generation
- Worker agents in multi-agent systems

**Sonnet 4.6** (Best coding model):
- Main development work
- Orchestrating multi-agent workflows
- Complex coding tasks
- Standard AI agent analysis nodes

**Opus 4.5** (Deepest reasoning):
- Complex architectural decisions (AI CEO strategic planning)
- Maximum reasoning requirements
- Research and financial analysis tasks
- Multi-step decision making

## AI-BOS Agent Model Mapping

| Agent | Recommended Model | Reason |
|-------|------------------|--------|
| AI CEO | Opus 4.5 | Strategic decisions require deep reasoning |
| AI CFO | Sonnet 4.6 | Financial analysis, forecasting |
| AI CMO | Sonnet 4.6 | Marketing optimization, A/B testing |
| AI COO | Haiku 4.5 | Operational tasks, status checks |
| Classification | Haiku 4.5 | Simple routing/classification |

## Context Window Management

Avoid last 20% of context window for:
- Large-scale refactoring
- Feature implementation spanning multiple files
- Debugging complex interactions

Lower context sensitivity tasks:
- Single-file edits
- Independent utility creation
- Documentation updates
- Simple bug fixes

## Extended Thinking + Plan Mode

Extended thinking is enabled by default, reserving up to 31,999 tokens for internal reasoning.

Control extended thinking via:
- **Toggle**: Option+T (macOS) / Alt+T (Windows/Linux)
- **Config**: Set `alwaysThinkingEnabled` in `~/.claude/settings.json`
- **Budget cap**: `export MAX_THINKING_TOKENS=10000`
- **Verbose mode**: Ctrl+O to see thinking output

For complex tasks requiring deep reasoning:
1. Ensure extended thinking is enabled (on by default)
2. Enable **Plan Mode** for structured approach
3. Use multiple critique rounds for thorough analysis
4. Use split role sub-agents for diverse perspectives

## Build Troubleshooting

If Python backend fails:
1. Check `ruff check backend/` for lint errors
2. Check `mypy backend/` for type errors
3. Check `pytest tests/` for test failures
4. Fix incrementally, verify after each fix

See `TOKEN_OPTIMIZATION.md` for automated model selection in the swarm.
