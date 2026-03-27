# DDD Refactor Design Spec

**Date:** 2026-03-27
**Goal:** Refactor all bounded contexts to follow strict DDD patterns for code quality, maintainability, and learning transfer to a future bank application.

## Problem

Domain logic leaks into presentation (BLoCs) and data (repositories) layers:
- BLoCs validate business rules (NIF format, name non-empty) instead of value objects
- Entities are anemic — pure data classes with no domain behavior
- Aggregates exist implicitly (Invoice + children) but boundaries aren't enforced
- No domain events — no audit trail, no reactive cross-context communication
- Raw primitives (`String`, `double`) used where validated value objects should exist

## Solution: 3-Layer Persistent Event Architecture + Full DDD

### New Packages
- `core/mollar_event_store` — Drift-backed persistent event storage with replay capability

### Modified Packages (per bounded context)
Each `core/*_domain` package gains:
- `lib/src/value_objects/` — self-validating immutable types
- `lib/src/events/` — domain event classes (past tense, immutable)
- Enriched entities with domain behavior methods

`mollar_core` gains:
- `lib/src/events/domain_event.dart` — base class
- `lib/src/events/event_bus.dart` — reactive stream interface
- `lib/src/value_objects/money.dart` — monetary value object

### Refactor Strategy
- **Per context, per pattern**: One branch per bounded context per DDD pattern
- **Context order**: Client → Catalog → Invoice → Settings
- **Pattern order**: Value Objects → Aggregates → Domain Events → Domain Services → Ubiquitous Language
- **Enforcement**: `DDD_RULES.md` at project root defines patterns, checklists, and smell tests

### Branch Naming
```
refactor/{context}-value-objects
refactor/{context}-aggregates
refactor/{context}-domain-events
refactor/{context}-domain-services
refactor/{context}-ubiquitous-lang
```

Plus one infrastructure branch before Client:
```
refactor/event-store-infrastructure
```

### Success Criteria
- All contexts pass the compliance checklist in DDD_RULES.md Section 9
- `melos run analyze` and `melos run test` pass on every branch
- No business logic in BLoCs (only dispatch use cases + map to UI state)
- No raw primitives for validated fields
- Every state-changing use case publishes a persisted domain event
- Event store enables crash recovery via `replayUndispatched()`

## Out of Scope
- Full event sourcing (rebuilding state from events)
- CQRS (separate read/write models)
- Saga/process managers
- Cross-context event subscriptions (deferred to future work)
