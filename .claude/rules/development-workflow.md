# Development Workflow

> This file describes the full feature development process for AI-BOS.

## Feature Implementation Workflow

0. **Research & Reuse** _(mandatory before any new implementation)_
   - **PyPI first:** Search for existing libraries before writing utility code. Prefer `langchain`, `langgraph`, `fastapi`, `sqlalchemy`, `pydantic` ecosystem packages.
   - **LangChain/LangGraph docs:** Confirm API behavior, patterns, and version-specific details before implementing agent code.
   - **GitHub code search:** `gh search code` for existing implementations of bank API integrations, LangGraph agent patterns.
   - Prefer adopting proven patterns over writing net-new code when it meets the requirement.

1. **Plan First**
   - Use **architect** agent for features affecting multiple services or the agent layer
   - Identify dependencies, integration contracts, and risks
   - Break down into phases (backend → agents → frontend)

2. **TDD Approach**
   - Write tests first (RED) — `pytest` + `pytest-asyncio`
   - Implement to pass tests (GREEN)
   - Refactor (IMPROVE)
   - Target 80%+ coverage for service layer

3. **Code Review**
   - Use **code-reviewer** agent immediately after writing code
   - Use **security-reviewer** for auth, bank API, or LLM tool changes
   - Address CRITICAL and HIGH issues before committing

4. **Pre-commit Checks**
   ```bash
   ruff check backend/ tests/
   ruff format backend/ tests/
   mypy backend/
   pytest tests/
   ```

5. **Commit & Push**
   - Atomic commits with conventional commit messages
   - See [git-workflow.md](./git-workflow.md) for commit format and PR process

## AI-BOS Specific Workflow

### Adding a New LangGraph Node
1. Define state schema changes (TypedDict)
2. Write unit test for the node function
3. Implement node with proper error handling
4. Add to graph with correct edges
5. Run `code-reviewer` + `security-reviewer`

### Adding a New Bank API Integration
1. Run **architect** agent to define integration contract
2. Create Pydantic models for request/response
3. Implement async client with rate limiting
4. Write tests with mocked HTTP responses
5. Run **security-reviewer** (mandatory for financial integrations)

### Adding a New FastAPI Endpoint
1. Define request/response Pydantic models
2. Write endpoint with proper auth dependency
3. Add OpenAPI metadata (tags, summary, description)
4. Write integration test
5. Run **code-reviewer**
