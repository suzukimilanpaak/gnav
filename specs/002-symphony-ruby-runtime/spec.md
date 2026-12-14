# Feature Specification: Symphony Ruby Runtime Selection

**Feature Branch**: `feature/symphony-ruby-runtime`

**Created**: 2026-12-13

**Status**: Draft

**Input**: Select the target project's Ruby and Bundler throughout Symphony workspace setup and subsequent agent execution, keeping version numbers in the project rather than reusable workflow commands.

**Tracking Issue**: https://github.com/suzukimilanpaak/gnav/issues/19

## User Scenarios & Testing

### User Story 1 - Prepare a new workspace (Priority: P1)

As the maintainer, I can start Symphony without its non-interactive hook shell selecting the system Bundler.

**Independent Test**: Parse the workflow front matter, check the hook shell syntax, and exercise the configured runtime initialisation with the installed Ruby and Bundler.

**Acceptance Scenarios**:

1. **Given** the project's Ruby and Bundler are installed, **When** `after_create` runs, **Then** it initialises rbenv, clones the repository, selects its `.ruby-version`, and runs `bundle install` using its `Gemfile.lock`.
2. **Given** runtime selection or cloning fails, **When** `after_create` runs, **Then** it stops instead of proceeding with the system Bundler or an incorrect checkout.

### User Story 2 - Resume an existing workspace (Priority: P1)

As the maintainer, I can retry an existing workspace without relying on `after_create` running again.

**Independent Test**: Exercise `before_run` in an existing disposable checkout with dependencies present and missing.

**Acceptance Scenarios**:

1. **Given** all locked dependencies are installed, **When** `before_run` runs, **Then** the project's Bundler checks the dependencies successfully.
2. **Given** locked dependencies are missing, **When** `before_run` runs, **Then** the project's Bundler attempts to install them.
3. **Given** runtime selection or dependency installation fails, **When** `before_run` runs, **Then** the hook fails and the agent does not start with an invalid runtime.

### User Story 3 - Launch the agent independently (Priority: P1)

As the maintainer, I can rely on the Codex process receiving the Ruby runtime independently of workspace hook exports.

**Independent Test**: Execute the configured Codex launch command through Symphony's `exec` shell prefix, substituting only the external Codex executable with a recorder that reports its environment and arguments.

**Acceptance Scenarios**:

1. **Given** a fresh launch shell, **When** Symphony executes the configured Codex command, **Then** it initialises rbenv and selects the project's Ruby before starting Codex, allowing child commands to resolve the project's Bundler from its lockfile.
2. **Given** Codex starts, **When** its arguments are inspected, **Then** the existing inheritance, model, reasoning effort, and app-server arguments are preserved exactly.
3. **Given** a child shell changes its executable search path, **When** the agent follows the repository runtime instructions, **Then** it explicitly restores the same runtime before running Ruby tools.
4. **Given** the parent shell exports another project's `RBENV_VERSION` and `BUNDLER_VERSION`, **When** a hook or Codex launch selects the runtime, **Then** those inherited overrides are cleared so the target project's configuration takes precedence.
5. **Given** another project specifies different installed Ruby and Bundler versions, **When** the same runtime commands run there, **Then** they select that project's versions without editing the workflow commands.

## Edge Cases

- Hooks and the app-server run in separate processes, so hook exports cannot configure later processes.
- `after_create` does not run again for an existing workspace.
- Missing rbenv, an unavailable configured Ruby, or required gem access produces a failed setup.
- Concurrent runtime initialisation must not rewrite shared rbenv shims.
- `before_remove` runs only Git commands and does not need Ruby initialisation.

## Requirements

### Functional Requirements

- **FR-001**: Initialise rbenv and select the target project's Ruby independently in `after_create`, `before_run`, and `codex.command`.
- **FR-002**: Let `bundle` resolve the target project's `Gemfile.lock` rather than pinning a Bundler version in shared commands or environment variables.
- **FR-003**: Keep the existing master clone command and fail before dependency installation when runtime selection or cloning fails.
- **FR-004**: Check dependencies before each attempt and install missing dependencies in existing workspaces.
- **FR-005**: Preserve existing tracker, polling, concurrency, Codex options, sandbox settings, and human merge approval.
- **FR-006**: Document the real non-interactive initialisation, installed prerequisites, and the separate-process boundary in the repository runtime instructions.
- **FR-007**: Disable automatic shim rewriting during shell initialisation so concurrent agents can select the installed runtime.
- **FR-008**: Clear inherited Ruby and Bundler version overrides before resolving the target project's runtime.
- **FR-009**: Record GNav's required Ruby 2.7.8 in `.ruby-version` and retain Bundler 2.1.4 in its existing `Gemfile.lock`.

## Success Criteria

- **SC-001**: The real initialisation selects the target project's Ruby and Bundler in non-interactive hook and launch shells, including GNav's Ruby 2.7.8 and Bundler 2.1.4.
- **SC-002**: New workspace setup, existing workspace dependency checking and installation, setup failure, and independent Codex launch have observed shell validation evidence.
- **SC-003**: An independent verifier reports specification mismatches and unmet project test or coverage gates without representing them as a complete pass.

## Assumptions

- Each worker already has rbenv, the target project's Ruby and Bundler versions, Git, and Codex installed and accessible.
- Target projects specify their Ruby in `.ruby-version` and their Bundler in `Gemfile.lock`; GNav currently requires Ruby 2.7.x and records Bundler 2.1.4.
- Application test and full-project coverage gaps are tracked separately in issue #17; this configuration change must report any remaining unmet gates honestly.
