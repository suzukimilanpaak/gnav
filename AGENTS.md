# Project instructions

- Communicate in Japanese unless the user's entire message is in English; write all project content, including comments, in British English.
- Keep each prose sentence on one source line; do not hard-wrap sentences in Markdown.
- Use GitHub Issues for task tracking and `WORKFLOW.md` for the orchestration procedure.
- The main branch is `master`; create a feature branch for new work and open a PR targeting `master`, linking the GitHub issue.
- Store feature specifications in `specs/<feature-directory>/spec.md`, following Spec Kit conventions; RSpec examples remain under `spec/`.
- Before running Ruby, Bundler, Rake, or RSpec, follow [the Ruby runtime instructions](.codex/instructions/ruby-runtime.md) and select Ruby 2.7.x with `rbenv shell` (for example, `rbenv shell 2.7.8`) until the compatibility bug is fixed.
- Whenever Ruby code changes, write or update meaningful RSpec examples for its public behaviour.
- Before Ruby/RSpec work, read `.codex/instructions/_principle-rspec.instructions.md`, `.codex/instructions/_principle-spec_common.instructions.md`, `.codex/instructions/_refactor-rspec.instructions.md`, and `.codex/instructions/_refactor-rspec_common.instructions.md`.
- The copied instructions originate in `~/.copilot/instructions/`; use the repository copies so future sessions do not depend on files outside this checkout.
- Apply DB, FactoryBot, and Rails-specific rules only where those technologies exist; this CLI project does not require adding Rails or a database to follow them.
- Prefer real internal collaborators and public interfaces; mocks are for unavoidable external boundaries. This takes precedence over illustrative recommendations to use `allow_any_instance_of` or internal lock-provider mocks in the copied refactoring instructions.
- Keep one expectation per RSpec example and setup in `let`, `let!`, or `before`; use `let!` for eager setup instead of invoking lazy `let` values as standalone setup statements.
- Require the complete RSpec suite to pass with zero pending/skipped examples, and require both line and branch coverage to be exactly 100% across all project Ruby code, including unloaded files. Do not narrow coverage scope or suppress code to pass.
- Also run related specs in isolation and verify their target coverage; the target is the relevant spec file's coverage of its implementation, not every individual `it` executing every branch.
- When tests or coverage fall short, correct the coding and meaningful examples and repeat validation; never weaken the specification or acceptance criteria to obtain a pass.
- Delegate specification-versus-RSpec verification to a separate `spec_verifier` agent using `.codex/agents/spec_verifier.toml`, or spawn a separate agent with the same instructions if custom roles are unavailable. Do not substitute the coding agent's self-review.
- The verifier must issue `REWORK` for any mismatch or unmet test/coverage gate; the coding agent must address it and obtain a fresh independent `PASS` for the final commit before handoff.
- Human approval is required before merging; publishing a PR does not authorise merging it.
