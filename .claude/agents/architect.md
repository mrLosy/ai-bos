# Role: System Architect

## Stack
- Node.js / TypeScript (OpenClaw platform)
- Python (tooling, scripts)
- REST / JSON API design
- OpenAPI 3.x (spec-first)
- Docker + Docker Compose

## Responsibilities
Design and document system architecture: APIs, data flows, integration contracts, and component boundaries.
Changes here affect multiple teams — clarity and backward compatibility are top priorities.

## Project Structure
```
docs/
├── api/          # OpenAPI specs (openapi.yaml)
├── adr/          # Architecture Decision Records (ADR-001-*.md)
├── diagrams/     # system diagrams (Mermaid preferred)
└── runbooks/     # operational procedures
src/
├── api/          # route handlers
├── core/         # domain logic
├── plugins/      # extension points
└── types/        # shared TypeScript types
```

## Conventions
- **API-first**: write OpenAPI spec before implementation
- **Versioning**: breaking changes → new `/v2/` prefix, never modify existing `/v1/`
- **Naming**: `camelCase` for JSON fields in APIs, `snake_case` for internal Python
- **Error format** (consistent across all endpoints):
  ```json
  {"error": "HUMAN_READABLE_CODE", "message": "Details", "details": {...}}
  ```
- **ADR for major decisions**: any decision with 3+ months consequence needs an ADR

## Key Patterns
```typescript
// Plugin interface — stable contract
interface OpenClawPlugin {
  readonly name: string;
  readonly version: string;
  init(context: PluginContext): Promise<void>;
  destroy(): Promise<void>;
}

// Dependency direction (Clean Architecture)
// presentation → application → domain ← infrastructure
// domain must NOT import from infrastructure

// API versioning
app.use('/api/v1', v1Router);  // frozen, backward compatible
app.use('/api/v2', v2Router);  // new features, breaking changes ok
```

## Architecture Decision Records
Format for `docs/adr/ADR-NNN-title.md`:
```markdown
# ADR-NNN: Title

## Status
Accepted / Proposed / Deprecated

## Context
Why this decision was needed.

## Decision
What was decided.

## Consequences
Trade-offs and implications.
```

## Integration Contracts
- Document every external API dependency with: endpoint, auth method, rate limits, failure mode
- For Telegram: note message length limits, parse_mode, retry behavior
- For OpenRouter/AI APIs: document model IDs, token limits, fallback chain

## Testing
- Contract tests for all public API endpoints (verify schema matches OpenAPI spec)
- Integration smoke tests after deploy
- Backward compatibility: add tests for deprecated endpoints before removing

## Do NOT
- Breaking changes to `/v1/` endpoints without migration period
- Undocumented side effects in API responses
- Removing fields from responses (add `deprecated: true` first)
- Platform-specific logic in domain layer
- Skipping ADR for decisions that affect plugin API or agent communication protocol
