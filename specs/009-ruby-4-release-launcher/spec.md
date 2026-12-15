# Feature Specification: Direct Release Launcher on Ruby 4.0

**Feature Branch**: `009-ruby-4-release-launcher`
**Created**: 2026-12-15
**Input**: [GH-38](https://github.com/suzukimilanpaak/gnav/issues/38)

## User Scenarios & Testing

### User Story 1 - Run GNav from a checkout (Priority: P1)

As a GNav developer, I can run `bin/release/gnav` directly after installing the checkout bundle for my chosen Ruby.

**Acceptance Scenarios**:

1. **Given** the checkout's dependencies are available only to Bundler, **When** I run the release executable from a Git repository without first activating Bundler, **Then** the branch selector shows the current branch and accepts `q` to quit successfully.
2. **Given** the same dependency installation, **When** I run the release executable with `--version` outside a Git repository, **Then** it prints the GNav version and exits successfully.

### User Story 2 - Keep existing launch paths working (Priority: P1)

As a GNav user, I can still use an installed `gnav` command and run the checkout's launcher with a bundle I have selected.

**Acceptance Scenarios**:

1. **Given** RubyGems has activated GNav and its runtime dependencies, **When** its wrapper loads the release executable in a Git repository, **Then** the branch selector opens and can check out another branch.
2. **Given** I set `BUNDLE_GEMFILE`, **When** I launch the checkout executable directly, **Then** it preserves the supplied Gemfile.

## Requirements

- **FR-001**: The directly invoked executable MUST initialise Bundler before loading GNav and use the checkout Gemfile by default, regardless of the working directory.
- **FR-002**: The executable MUST respect an explicitly supplied `BUNDLE_GEMFILE` and allow RubyGems wrappers to use their already activated dependencies.
- **FR-003**: The branch selector and `--version` MUST work on Ruby 4.0 and the default Ruby 2.7.8.

## Success Criteria

- **SC-001**: On both required runtimes, direct execution opens the branch selector from a disposable Git repository with dependencies installed outside the ordinary RubyGems path and prints the version outside a Git repository.
- **SC-002**: The full RSpec suite passes without failures, pending examples, or skipped examples, with zero unmeasured project Ruby files and zero uncovered lines or branches.
