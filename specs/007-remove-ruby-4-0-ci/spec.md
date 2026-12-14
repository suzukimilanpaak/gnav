# Feature Specification: Remove Ruby 4.0 from CI

**Feature Branch**: `007-remove-ruby-4-0-ci`
**Created**: 2026-12-14
**Input**: [GH-33](https://github.com/suzukimilanpaak/gnav/issues/33)

## User Scenarios & Testing

### User Story 1 - Run RSpec on the remaining CI versions (Priority: P1)

As a maintainer, I want the push-triggered RSpec workflow to skip Ruby 4.0 so CI runs on the six remaining Ruby versions.

**Acceptance Scenario**:

1. **Given** a push that triggers the RSpec workflow, **When** GitHub Actions expands its Ruby matrix, **Then** it schedules jobs for Ruby `3.4`, `3.3`, `3.2`, `3.1`, `3.0` and `2.7`.

## Requirements

- **FR-001**: Remove the `4.0` entry from the RSpec workflow's Ruby matrix, superseding that part of [the earlier matrix specification](../005-ruby-ci-matrix/spec.md).
- **FR-002**: Retain all six other version strings and the existing push trigger and job steps.

## Success Criteria

- **SC-001**: The parsed workflow matches the previous configuration after removing the single `4.0` entry.
