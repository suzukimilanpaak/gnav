# Feature Specification: Hello Hotkey

**Feature Branch**: `012-hello-hotkey`
**Created**: 2026-12-18
**Input**: [GH-45](https://github.com/suzukimilanpaak/gnav/issues/45)

## User Scenarios & Testing

### User Story 1 - Show a styled Hello greeting (Priority: P1)

As a GNav user, I can press `h` to display a styled `Hello` above the current selector while continuing to browse branches and tags.

**Independent Test**: Launch the release executable in a disposable Git repository containing a tag, then press `h`, `t`, `h`, `w`, `b` and `q` in a colour-capable terminal.

**Acceptance Scenarios**

1. **Given** the branch selector opens, **When** I read its key hints, **Then** I see `h` and `w` and the greeting area is empty.
2. **Given** either selector is open in a colour-capable terminal, **When** I press `h`, **Then** a Doom banner reading `Hello` appears in bright yellow on blue above the selector, and the selector keeps its own styling.
3. **Given** output is redirected or `NO_COLOR` is set, **When** I press `h`, **Then** the same Doom lettering appears without colour.
4. **Given** another branch is highlighted, **When** I press `h` and then Enter, **Then** GNav checks out that branch.
5. **Given** the tag selector is open, **When** I press `h` twice and then alternate between `w` and `h`, **Then** each redraw shows a single banner corresponding to the latest key and I can still return to the branch selector and quit.

## Requirements

- **FR-001** Both selectors MUST advertise lowercase `h` alongside `w` and open without a greeting.
- **FR-002** Pressing `h` MUST display the exact text `Hello` in the TTY::Font Doom typeface above the current selector.
- **FR-003** The greeting MUST use bright yellow letters on a blue background in a colour-capable terminal and reset its styling before the selector.
- **FR-004** GNav MUST preserve the Doom lettering for redirected output and when `NO_COLOR` is set.
- **FR-005** Each redraw MUST show at most one banner, using `Hello` for `h` and the existing `Hello World!!` for `w`, while preserving navigation, selection, mode switching and quitting.

## Success Criteria

- **SC-001** The release executable shows the styled `Hello` from `h` in a disposable repository and continues to accept `w`, `t`, `b` and `q`.
