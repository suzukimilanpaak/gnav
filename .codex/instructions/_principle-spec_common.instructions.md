---
name: principles-spec_common
applyTo: '**/*'
---

## Testing Principle: Do Not Add Test-Only Methods

### Core rule (non-negotiable)

- Never add methods, functions, flags, or branches in production code only to make tests easier.

### What to do instead

- Verify behaviour through public APIs (component props/events, exported functions, service interfaces).
- If internal logic is hard to test, extract it into a small pure function/module with real product value, then test that module.
- Use dependency injection for external boundaries (API clients, storage, time) instead of adding test hooks.
- When checking test coverage for a specific source file, do not rely only on results after running the entire suite; run and verify the relevant tests in isolation.
- Make sure each single unit test achieves 100% coverage of its target code.

### Anti-patterns

- `forTest`, `testOnly`, `__test__`, `debug*` methods in production modules.
- Conditional logic such as `if (process.env.NODE_ENV === 'test')` in business logic, except unavoidable framework-level setup.
- Exporting otherwise private internals only for test access.

### Exception policy

- If a test-only seam seems unavoidable, stop and ask for explicit approval before implementing.

## Testing Principle: Minimise Mocks In Unit Tests

### Core rule (non-negotiable)

- Keep mocks to the minimum necessary in unit tests.
- In tests that verify vertical integration, do not mock internal modules called by the module under test.

### Why

- Excessive internal mocking hides interface drift between collaborating modules.
- When called module interfaces change, heavily mocked tests can still pass while real integration is already broken.

### Vertical integration (generalised)

- Vertical integration means a request or event path that crosses multiple internal layers in one product flow.
- Typical examples include UI layer -> application layer -> domain layer -> infrastructure layer, or API entrypoint -> orchestration -> domain model -> presenter.

### Practical guidance

- Prefer real internal collaborators for vertical-path tests.
- Use mocks for true external boundaries only (for example, third-party APIs, cloud services, message brokers, system clock, random generators).
- If test speed or setup cost becomes high, reduce fixture/setup complexity first; do not immediately replace internal collaborators with mocks.


Source: `~/.copilot/instructions/_principle-spec_common.instructions.md`; copied into this repository for Codex, with British English spelling and prose wrapping adjusted. Repository-specific rules in `AGENTS.md` take precedence over conflicting guidance or illustrative examples.
