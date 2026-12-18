# Feature Specification: Prettier Hello World

**Feature Branch**: `011-prettier-hello-world`
**Created**: 2026-12-18
**Input**: [GH-43](https://github.com/suzukimilanpaak/gnav/issues/43)

## User Scenarios & Testing

### User Story 1 - Display a larger greeting (Priority: P1)

As a GNav user, I can press `w` to see a larger, colourful Hello World banner above the current selector.

**Independent Test**: Launch the release executable in a disposable Git repository, press `w` at the branch selector and check the banner and selector, then use `t`, `b` and `q`.

**Acceptance Scenarios**

1. **Given** the branch selector opens in a colour-capable terminal, **When** I press `w`, **Then** a larger `Hello World!!` appears in bright yellow on a blue background above the selector, with the selector retaining its own styling.
2. **Given** output is redirected or `NO_COLOR` is set, **When** I press `w`, **Then** the same larger lettering appears without foreground or background decoration.
3. **Given** a branch is highlighted, **When** I press `w` and then Enter, **Then** GNav checks out that branch.
4. **Given** the greeting is visible and the repository has a tag, **When** I press `t` and then `b`, **Then** the tag and branch selectors open in order.
5. **Given** the tag selector is open, **When** I press `w` twice, **Then** each redraw contains one banner.

## Requirements

- **FR-001** GNav MUST continue to advertise `w` beside the branch and tag shortcuts, and keep the banner hidden until `w` is pressed.
- **FR-002** The banner MUST render the exact text `Hello World!!` using the TTY::Font Doom typeface, which occupies 64 columns and eight rows.
- **FR-003** In a colour-capable terminal, the banner MUST use bright yellow lettering and a blue background across the banner, with a style reset before the selector.
- **FR-004** GNav MUST preserve the Doom lettering when output is redirected or terminal colour is disabled with `NO_COLOR`.
- **FR-005** Showing or redrawing the banner MUST preserve the highlighted choice and branch and tag shortcuts, and repeated presses MUST keep a single banner per redraw.

## Success Criteria

- **SC-001** In a disposable Git repository, the release executable displays the enlarged greeting through `w` and continues to accept branch and tag shortcuts.
