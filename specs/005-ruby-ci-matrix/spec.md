# Feature Specification: Ruby 3.3, 3.4 and 4.0 CI Support

**Feature Branch**: `005-ruby-ci-matrix`

**Created**: 2026-12-14

**Status**: Implemented

**Tracking Issue**: https://github.com/suzukimilanpaak/gnav/issues/26

**Follow-up Issue**: https://github.com/suzukimilanpaak/gnav/issues/30

## User Scenarios & Testing

### User Story 1 - Verify compatibility on newer Ruby versions (Priority: P1)

As a GNav maintainer, I can see the complete RSpec suite and coverage gate run on Ruby 3.3, 3.4 and 4.0 for each push.

**Independent Test**: Inspect the workflow matrix and run the locked bundle and complete RSpec suite on each added runtime.

**Acceptance Scenarios**:

1. **Given** a push to the repository, **When** the RSpec workflow runs, **Then** it creates separate jobs for Ruby 3.3, 3.4 and 4.0.
2. **Given** each added runtime, **When** the job installs dependencies and runs `bundle exec rspec`, **Then** the locked bundle installs and all examples pass without pending or skipped examples.
3. **Given** each added runtime, **When** the suite completes, **Then** every project Ruby file is measured with zero uncovered lines and branches.

### User Story 2 - Retain existing compatibility checks (Priority: P1)

As a GNav maintainer, I continue to receive CI results for the existing Ruby versions while the development shell retains its project default.

**Independent Test**: Compare the matrix with the base branch and run the suite in the documented Docker development shell.

**Acceptance Scenarios**:

1. **Given** a push to the repository, **When** the RSpec workflow runs, **Then** Ruby 3.2, 3.1, 3.0 and 2.7 each run the complete RSpec suite and coverage gate, with a single job for the Ruby 2.7 series.
2. **Given** the default development shell, **When** a maintainer invokes `bin/dev`, **Then** `.ruby-version` continues to select Ruby 2.7.8.

## Edge Cases

- Every matrix value is a quoted string, preserving `4.0` and `3.0` when YAML is parsed.
- A failed dependency installation, failing example, pending or skipped example, unmeasured Ruby file, uncovered line, or uncovered branch must fail its job.
- Compatibility changes must retain the existing public CLI behaviour and support for all seven matrix entries.

## Requirements

- **FR-001**: Add Ruby `3.3`, `3.4` and `4.0` to the existing push-triggered RSpec workflow matrix.
- **FR-002**: Retain Ruby `3.2`, `3.1`, `3.0` and `2.7`, remove the explicit `2.7.5` entry, and use the same dependency installation and full-suite command for every entry.
- **FR-003**: Keep dependency installation reproducible and make the locked bundle install on each matrix runtime.
- **FR-003a**: Use Bundler 2.4.22, retaining Ruby 2.7 compatibility and superseding the Bundler 2.1.4 requirement in `specs/002-symphony-ruby-runtime/spec.md`.
- **FR-003b**: Declare `logger` and `ostruct` as runtime dependencies and `irb` as a development and test dependency so Bundler makes the required libraries available on Ruby 4.0.
- **FR-004**: Require zero failing, pending or skipped examples and exactly 100% line and branch coverage across all project Ruby files.
- **FR-005**: Preserve `.ruby-version` at `2.7.8` and verify any Ruby compatibility changes through public interfaces with meaningful RSpec examples.

## Success Criteria

- **SC-001**: GitHub Actions reports successful RSpec jobs for all seven matrix entries.
- **SC-002**: Fresh full-suite coverage reports for Ruby 3.3, 3.4 and 4.0 contain zero uncovered lines, zero uncovered branches and zero unmeasured project Ruby files.
- **SC-003**: Related specs run in isolation with complete coverage of their implementation targets, and a separate verifier returns `PASS` for the final reviewed content.

## Verification

Run Ruby commands through `bin/dev` and select additional installed versions with `rbenv shell` inside its development shell.
Run `bundle install` and `bundle exec rspec` for each added version, using a distinct `COVERAGE_DIR` for every report.
Inspect `.github/workflows/rspec.yml` directly for the push trigger, quoted matrix values, frozen dependency installation and shared full-suite command.
Use the existing isolated target mappings in `specs/004-ruby-rspec-coverage/spec.md` for any implementation affected by compatibility changes.
Inspect raw `coverage.json` measurements and compare their file list with the project Ruby files, including Ruby entry points and build declarations.
