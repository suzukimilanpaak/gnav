---
name: refactor-rspec-common
applyTo: '**/*_spec.rb'
---

## Vertical Integration Rule (Rails/RSpec)

- In unit tests, minimise mocks as much as possible.
- In tests intended to verify vertical integration, do not mock internal modules called by the module under test.

### Why

- If called module interfaces change, mocked tests can keep passing while the actual integration path is already broken.
- Prefer tests that fail on real interface drift rather than tests that only verify mocked message passing.

### Rails vertical integration examples

- Controller -> Models
- Controller -> Helpers -> Views
- Controller -> Service Objects -> Middlewares
- Controller/Job -> Domain service -> ActiveRecord model callbacks/transactions

### Practical guidance for RSpec

- Keep internal Rails collaborators real when testing a vertical flow.
- Use Request specs or integration-oriented specs for cross-layer behaviour.
- Use mocks only for external boundaries such as third-party HTTP APIs, cloud services, queues, and system-level time/random sources.

Source: `~/.copilot/instructions/_refactor-rspec_common.instructions.md`; copied into this repository for Codex, with British English spelling and prose wrapping adjusted. Repository-specific rules in `AGENTS.md` take precedence over conflicting guidance or illustrative examples.
