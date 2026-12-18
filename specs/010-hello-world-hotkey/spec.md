# Feature Specification: Hello World Hotkey

**Feature Branch**: `010-hello-world-hotkey`
**Created**: 2026-12-18
**Input**: [GH-41](https://github.com/suzukimilanpaak/gnav/issues/41)

## User Scenarios & Testing

### User Story 1 - Show a terminal greeting (Priority: P1)

As a GNav user, I can press `w` on the same selector screen that offers the branch and tag shortcuts to display a decorated greeting.

**Acceptance Scenarios**

1. **Given** I launch GNav in a Git repository, **When** the branch selector opens, **Then** its key hints include `w` alongside `b` and `t`, and the greeting is hidden.
2. **Given** the branch selector is open, **When** I press `w`, **Then** the selector shows `Hello World!!` in a TTY::Font typeface.
3. **Given** I have highlighted another branch, **When** I press `w` and then Enter, **Then** GNav checks out the highlighted branch.
4. **Given** the greeting is visible and the repository has a tag, **When** I press `t` and then `b`, **Then** the tag and branch selectors open in order.
5. **Given** the tag selector is open, **When** I press `w` twice, **Then** the greeting appears above the tag selector and occupies the same number of rows after the second press.

## Requirements

- **FR-001** GNav MUST advertise the `w` hotkey alongside `b` and `t` on the selector screen.
- **FR-002** Pressing `w` in a branch or tag selector MUST show the exact text `Hello World!!` using TTY::Font and keep the current selection active.
- **FR-003** Repeated presses MUST keep a single banner on the current selector, and the existing `t` and `b` shortcuts MUST remain usable.

## Success Criteria

- **SC-001** The release executable in a disposable Git repository displays the styled greeting via `w` and continues to accept branch and tag shortcuts.
