# Phase 5: App Event Bus Wiring — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the concrete `PersistentEventBus` in the app package, wire it into DI, and add crash recovery replay on startup.

**Architecture:** `PersistentEventBus` implements `EventBus` (from `mollar_core`). It uses `DriftEventStore` (from `mollar_event_store`) to persist events before broadcasting via a `StreamController`. On app startup, `replayUndispatched()` reads persisted-but-not-dispatched events and re-broadcasts them.

**Tech Stack:** Dart 3.11, drift, get_it, StreamController

**Prerequisite:** All Phases 0-4 merged. All use cases already inject `EventBus` and call `publish()`.

**Branch:** `refactor/app-event-bus-wiring`

**Reference:** `DDD_RULES.md` Section 6, Layer 3

---

## Single Branch: `refactor/app-event-bus-wiring`

### Task 1: Implement PersistentEventBus

**Files:**
- Create: `app/lib/src/events/persistent_event_bus.dart`
- Modify: `app/lib/src/di/injection.dart`
- Test: `app/test/events/persistent_event_bus_test.dart`

**Tasks:**
- [ ] Create `PersistentEventBus implements EventBus` with constructor taking `EventStore`.
- [ ] `publish()`: call `_eventStore.persist(event)`, then `_controller.add(event)`, then `_eventStore.markDispatched(event.eventId)`.
- [ ] `on<T>()`: return `_controller.stream.where((e) => e is T).cast<T>()`.
- [ ] `allEvents`: return `_controller.stream`.
- [ ] `replayUndispatched()`: read `_eventStore.getUndispatched()`, for each stored event broadcast through `_controller` and mark dispatched. Note: replay broadcasts `StoredEvent` data — subscribers that need typed events will need deserialization (out of scope for Phase 5, subscribers can filter by `eventType` string).
- [ ] Register `PersistentEventBus` as lazy singleton for `EventBus` in DI, after `DriftEventStore` registration.
- [ ] Register `DriftEventStore` as lazy singleton for `EventStore` in DI, using `sl<GeneratedDatabase>()`.
- [ ] Call `await sl<EventBus>().replayUndispatched()` during app initialization (in `initDependencies()` or `main()`, after database is ready).
- [ ] Test with in-memory DB: persist-then-dispatch order, replay after simulated crash (persist without dispatch, verify replay picks them up), stream subscriptions receive correct events.
- [ ] `melos run analyze` && `melos run test`.

---

## Final Verification

After this branch merges, the entire DDD refactor is complete. Run:

- [ ] `melos run analyze` — zero issues across all 15 packages
- [ ] `melos run test` — all green across all packages
- [ ] Walk through DDD_RULES.md Section 9 compliance checklist for ALL contexts
- [ ] Verify the DDD_RULES.md glossary: all "TO CREATE" items are marked ✅ DONE
