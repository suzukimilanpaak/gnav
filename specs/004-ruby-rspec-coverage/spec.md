# Feature Specification: RSpec Coverage on Ruby 2.7.5 and 3.2

**Feature Branch**: `feature/004-ruby-rspec-coverage`

**Created**: 2026-12-14

**Status**: Implemented

**Tracking Issue**: https://github.com/suzukimilanpaak/gnav/issues/21

## User Scenarios & Testing

### User Story 1 - Select a branch or tag (Priority: P1)

As a GNav user, I can open the selector in a Git repository, choose a branch or tag, and see the outcome of checkout.

**Independent Test**: Run the executable and prompt specs against disposable Git repositories with known commit dates and give the real terminal prompt scripted input.

**Acceptance Scenarios**:

1. **Given** a repository with a current branch, **When** I run `gnav`, **Then** it opens the branch selector and marks the current branch with `*`.
2. **Given** a branch list, **When** I use `j` or `k` and press Enter, **Then** Git checks out the selected branch.
3. **Given** a tagged repository, **When** I press `t`, **Then** I see the tag selector, can press Enter to check out a tag, and can use `b` to return to branches.
4. **Given** the selector is open, **When** I press `q` or Ctrl+C, **Then** I can leave the selector without choosing a branch or tag.
5. **Given** the selected branch would overwrite local changes, **When** Git refuses checkout, **Then** GNav displays the Git error and the original branch stays checked out.
6. **Given** any working directory, **When** I run `gnav --version`, **Then** it prints the release version and exits successfully.

### User Story 2 - Identify recent and current references (Priority: P1)

As a GNav user, I can identify the current branch or tag in a list ordered by commit date.

**Independent Test**: Run the branch and tag specs against real Git histories with commits at distinct dates.

**Acceptance Scenarios**:

1. **Given** branches at commits of different ages, **When** I list the branches, **Then** the newest appears first and the checked-out branch has a `*` marker.
2. **Given** a detached HEAD, **When** I list the branches, **Then** only named branches appear and none has a current branch marker.
3. **Given** tags on separate commits, **When** I list the tags, **Then** the newest appears first and the tag on the current commit has a `*` marker.

### User Story 3 - Verify changes on both Ruby versions (Priority: P1)

As a GNav maintainer, I can run the same suite on Ruby 2.7.5 and Ruby 3.2 and identify any uncovered project code.

**Independent Test**: Select each Ruby with rbenv inside `bin/dev`, run the full suite and each related spec in isolation, and inspect the coverage reports for raw line and branch counts and unmeasured files.

**Acceptance Scenarios**:

1. **Given** either supported test runtime and the locked bundle, **When** I run `bundle exec rspec`, **Then** every example passes and the command requires zero uncovered project lines and branches and zero unmeasured Ruby files.
2. **Given** an uncovered line, uncovered branch, unmeasured Ruby file, or pending or skipped example, **When** I run the full suite, **Then** it reports the gap and exits unsuccessfully.
3. **Given** I compare the change with the base branch, **When** I inspect the production sources and Ruby version file, **Then** their contents match the base branch.

## Edge Cases

- A repository with no tags has an empty tag list and the selector displays `No tags were found` when the user presses `t`.
- A commit without an exact tag shows the existing tags with no current tag marker.
- A detached HEAD omits Git's synthetic detached branch entry while preserving the real branch names.
- A checkout error reports Git's message and leaves the current branch checked out.

## Requirements

- **FR-001**: Exercise the executable, default branch view, movement controls, branch and tag checkout, menu switches, quit and interrupt keys, and checkout errors through their public entry points.
- **FR-002**: Verify the real branch and tag listings, including ordering, labels, choice values, detached HEAD, and repositories with no tags.
- **FR-003**: Verify that clearing a menu clears room for ten choices and both instruction lines.
- **FR-004**: Verify that the Gemfile declares the project and RSpec, RubyGems declares `gnav` as an executable, Rake defaults to the spec task, and the developer console makes GNav available in IRB.
- **FR-005**: Start Ruby line and branch measurement before the application loads and report raw coverage for all project Ruby source, Ruby entry points and Ruby build declarations.
- **FR-006**: Fail the full run for uncovered lines, uncovered branches, unmeasured Ruby files, or pending or skipped examples.
- **FR-007**: Run the full coverage gate on Ruby 2.7.5 and Ruby 3.2 in GitHub Actions, retaining the existing matrix entries.
- **FR-008**: Preserve the production Ruby files and the default project Ruby version.

## Success Criteria

- **SC-001**: The full suite reports zero failures and zero pending or skipped examples on Ruby 2.7.5 and Ruby 3.2.
- **SC-002**: Each full run reports all project Ruby sources, with zero missed lines and branches and zero unmeasured files.
- **SC-003**: Each related spec run in isolation has complete coverage of its implementation targets.
- **SC-004**: The full coverage gate rejects a line gap, branch gap, an unloaded Ruby file and a skipped example in separate verification runs.

## Verification

Run `bundle exec rspec` inside `bin/dev` with `RBENV_VERSION` set to the desired installed version.
Each run writes its own raw measurements to `coverage/coverage.json` by default, and `COVERAGE_DIR` selects another report directory.

For an isolated run, set `GNAV_COVERAGE_TARGETS` to the corresponding file paths separated by `:` and pass exactly one spec file path to RSpec.
The full suite always checks the entire project, even if `GNAV_COVERAGE_TARGETS` is set.
The report retains every project Ruby file and records the targets checked for that run.

| RSpec file | Coverage targets |
|------------|------------------|
| `spec/bin/release/gnav_spec.rb` | `bin/release/gnav` |
| `spec/development_spec.rb` | `Gemfile:Rakefile:bin/console:gnav.gemspec` |
| `spec/git_prompt_spec.rb` | `lib/git_prompt.rb` |
| `spec/gnav/version_spec.rb` | `lib/gnav/version.rb` |
| `spec/gnav_spec.rb` | `lib/gnav.rb` |
| `spec/monkey_patches/tty/prompt_spec.rb` | `lib/monkey_patches/tty/prompt.rb` |
| `spec/treeish/branch_spec.rb` | `lib/treeish.rb:lib/treeish/base.rb:lib/treeish/branch.rb` |
| `spec/treeish/tag_spec.rb` | `lib/treeish/tag.rb` |
