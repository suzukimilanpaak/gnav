# Feature Specification: Ruby 4.0 Support

**Feature Branch**: `008-ruby-4-0-support`
**Created**: 2026-12-14
**Input**: [GH-35](https://github.com/suzukimilanpaak/gnav/issues/35)

## User Scenarios & Testing

### User Story 1 - Navigate a repository on Ruby 4.0 (Priority: P1)

As a GNav user on Ruby 4.0, I can launch the CLI and switch Git branches with the selector.

**Acceptance Scenarios**:

1. **Given** GNav and its runtime dependencies are installed, **When** I run `gnav --version` outside a Git repository, **Then** it prints the release version and exits successfully.
2. **Given** a Git repository with a checked-out branch and one other branch, **When** I launch the executable, move down with `j`, and press Enter, **Then** Git reports the selected branch as current.

### User Story 2 - Check Ruby 4.0 on each push (Priority: P1)

As a maintainer, I can see the Ruby 4.0 build result alongside the existing compatibility checks.

**Acceptance Scenario**:

1. **Given** a push, **When** GitHub Actions expands the RSpec matrix, **Then** it runs the locked dependency installation and full RSpec suite on Ruby `4.0`, `3.4`, `3.3`, `3.2`, `3.1`, `3.0` and `2.7`.

## Requirements

- **FR-001**: The GNav executable MUST support the version option and interactive branch checkout on Ruby 4.0.
- **FR-002**: Restore Ruby `4.0` as a string in the push-triggered RSpec matrix, superseding the removal in [the previous specification](../007-remove-ruby-4-0-ci/spec.md).
- **FR-003**: Retain the other six matrix values and the same frozen dependency installation and full-suite steps for every runtime.

## Success Criteria

- **SC-001**: The version and checkout scenarios succeed on Ruby 4.0.
- **SC-002**: All seven GitHub Actions jobs pass with zero failing, pending or skipped examples and zero uncovered lines, uncovered branches or unmeasured project Ruby files.
