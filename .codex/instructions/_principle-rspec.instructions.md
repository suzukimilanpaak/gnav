---
name: principles-rspec
applyTo: '**/*_spec.rb'
---

## RSpec: DB-Backed Tests Over Isolation Mocks

### Principle

Prefer DB-backed tests using FactoryBot over mock-heavy isolationist specs.

Isolationist specs (unit tests that mock every collaborator) couple tests to internal interfaces. When a mocked module's interface changes, the mock silently diverges from reality and the spec gives false confidence.

A DB-connected test exercises real object graphs and catches interface breakage automatically. The overhead is negligible in practice.

### Rules

- **Always use FactoryBot** to create test data. Never hand-roll fake model classes (`FakeClient`, `FakeBusiness`, etc.) as substitutes for real ActiveRecord objects.
- **Do not write Controller specs.** Prefer Request specs for HTTP endpoint behaviour, and model/service specs for domain logic; for vertical integration verification, use Request specs as the primary form, keep internal called modules real, and mock only external responses when terminal modules call external services.
- **Avoid mocking** unless the collaborator is a true external boundary (e.g., a third-party HTTP API, a message queue, a cloud storage service).
- **Use `instance_double` / `class_double`** only for external service clients that cannot or should not hit real endpoints in tests (e.g., `SBCCommonERMServiceClient`).
- For internal Ruby objects and ActiveRecord models, use real instances backed by the test database.

### Acceptable mock targets

- External HTTP/API clients (e.g., ERM service, S3 uploaders)
- Time (`freeze_time`, `travel_to`)
- SecureRandom when a deterministic value is required

### Anti-patterns to avoid

- Defining `FakeXxx` classes inside `describe` blocks to stand in for AR models
- Stubbing `FactoryBot`-creatable records with `double` or `instance_double`
- `$LOAD_PATH` shims added to work around missing DB tables in unit test environments
- Adding new controller specs for request/response behaviour that should be covered by request specs

### Operating baseline (default behaviour)

- Rule: Unless there is a clear and explicit reason, do **not** use fixtures for test data creation.
- Rule: Do **not** replace mocks with hand-written classes in spec files.
- Rule: Do **not** create FactoryBot factories that depend on fixture data.
- Rule: Do **not** define helper functions in spec files only for generating mock objects.
- Rule: Avoid `allow` as much as possible; keep stubbing minimal and only where strictly necessary.
- Rule: Use FactoryBot as the default way to create test data unless there is a strong reason not to.
- Rule: Keep each `it` focused on a single expectation by default. Use multiple `expect` calls only when they describe one inseparable behaviour.
- Rule: Put setup in `before`/`let` and keep setup code out of `it` examples whenever possible.
- Rule: Do not force eager creation by calling `let` variables from `before`; use `let!` for eager setup instead.
- Rule: Never invoke a lazy `let` variable as a standalone line inside `before` (for example, `service_dependency`). If eager initialization is required, convert that setup to `let!` and keep `before` focused on action execution only.
- Rule: Use Faker to generate random values in specs (e.g., `Faker::Name.name`, `Faker::Internet.email`). Never hardcode sample data or use manual randomization (`SecureRandom`, `rand`, etc.) unless there is a specific reason.
- Rule: Even when private methods need verification, do not call them directly in specs. Test them through the public method that uses them.
- Rule: If a method is too complex to test (for example, it requires too many mocks), ask the user whether to propose separation of concerns (class extraction) before proceeding.
- Rule: When a method can return multiple different value types, always confirm and validate each expected type path. `nil` is allowed as an exception.
- Rule: When different argument types are assumed in a spec file or across multiple files, confirm which type is expected for each case. Exclude generic arguments that do not assume a concrete type, such as args/options in Ruby.

- Rule: Keep related mock wiring centralised around the primary mock object. Reason: Scattered wiring makes it hard to see what each mock controls and increases maintenance mistakes. Example:

```ruby
# before (scattered)
let(:lock_provider) { instance_double(AsMessaging::QuietLockManagerProvider) }

before do
  allow(AsMessaging::QuietLockManagerProvider).to receive(:new).and_return(lock_provider)
  allow(lock_provider).to receive(:with_lock).and_yield
end

# after (centralised)
let(:lock_provider) do
  instance_double(AsMessaging::QuietLockManagerProvider).tap do |provider|
    allow(AsMessaging::QuietLockManagerProvider)
      .to receive(:new)
      .and_return(provider)
    allow(provider)
      .to receive(:with_lock)
      .and_yield
  end
end

before do
  lock_provider
end
```

- Rule: Always fold `allow` call chains across multiple lines. Reason: Multi-line chaining makes receiver, method, and return behaviour easier to scan and review. Example:

```ruby
# before
allow(AsMessaging::QuietLockManagerProvider).to receive(:new).and_return(lock_provider)

# after
allow(AsMessaging::QuietLockManagerProvider)
  .to receive(:new)
  .and_return(lock_provider)
```

- Rule: Always fold `expect` call chains across multiple lines. Reason: Multi-line chaining makes receiver, method, and return behaviour easier to scan and review. Example:

```ruby
# before
expect(event.reload.data).to include('client_id' => client.id)

# Fold expectation if actual is folded
expect(
  event.reload.status
).to eq(PlatformIntegration::StoredDocsEventState::STATUS_FAILED)

# after
expect(
  event.reload.data
).to include(
  'client_id' => client.id
)
expect(
  event.reload.status
).to eq(
  PlatformIntegration::StoredDocsEventState::STATUS_FAILED
)
```

### Branch Coverage Check for `||` and `?:`

- Test both branches explicitly: for `||`, verify both the left-hand operand being truthy and falsy; for `?:`, test both true and false conditions.
- Confirm uncovered branch lines via the coverage report (e.g., `coverage/`). Mark lines that never execute as deliberate gaps.
- If a branch is intentionally unreachable, document the reason in a spec comment above the related test block.


Source: `~/.copilot/instructions/_principle-rspec.instructions.md`; copied into this repository for Codex, with British English spelling and prose wrapping adjusted. Repository-specific rules in `AGENTS.md` take precedence over conflicting guidance or illustrative examples.
