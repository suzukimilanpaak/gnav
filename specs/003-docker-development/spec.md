# Feature Specification: Docker Development with rbenv

**Feature Branch**: `feature/docker-development`

**Created**: 2026-12-14

**Status**: Draft

**Input**: Run Ruby development in Docker to remove host SDK dependencies, keep Symphony and Codex on the host, and allow Ruby versions to be changed with rbenv inside Docker.

**Tracking Issue**: https://github.com/suzukimilanpaak/gnav/issues/22

## User Scenarios & Testing

### User Story 1 - Install and test on Linux (Priority: P1)

As a developer, I can install native gems and run RSpec without configuring Ruby or a macOS SDK on my host.

**Independent Test**: Build the real image, run `bin/setup`, load the compiled `debug_inspector` extension on Linux, and execute the complete RSpec suite through `bin/dev`.

**Acceptance Scenarios**:

1. **Given** Docker and Compose are available, **When** `bin/setup` runs, **Then** rbenv installs and selects the project's Ruby inside Docker and Bundler installs its dependencies.
2. **Given** a lockfile specifies Bundler, **When** it is missing from the selected Ruby, **Then** the entrypoint installs that version before running the requested command.
3. **Given** dependencies are installed, **When** `bin/dev bundle exec rspec` runs, **Then** RSpec executes inside Linux and reports its actual result.
4. **Given** a command fails, **When** it runs through `bin/dev`, **Then** its failure is returned to the caller.

### User Story 2 - Change Ruby with rbenv (Priority: P1)

As a developer, I can install multiple Ruby versions and select one per project or shell inside Docker.

**Independent Test**: Install another real Ruby with `bin/dev rbenv install`, select it in an interactive shell, and verify both versions remain available in a later disposable container.

**Acceptance Scenarios**:

1. **Given** a second Ruby is installed with rbenv, **When** a new container starts, **Then** both installed versions remain available.
2. **Given** the project selects a Ruby in `.ruby-version`, **When** an ordinary development command runs, **Then** that version is selected with `rbenv shell` inside Docker.
3. **Given** an interactive Bash session, **When** `rbenv shell` selects another installed Ruby, **Then** Ruby changes for that shell without rewriting the project file.
4. **Given** a missing project version, **When** `bin/dev rbenv install` runs, **Then** installation is possible without a previous successful project initialisation.
5. **Given** `rbenv local` changes a disposable project's version, **When** a subsequent container runs Ruby, **Then** it follows the updated project file.

### User Story 3 - Continue Symphony orchestration (Priority: P1)

As the maintainer, I can keep Symphony and Codex on the host while their Ruby work uses the same Docker environment as manual development.

**Independent Test**: Inspect and execute the setup commands from the parsed workflow in a disposable checkout, confirming that no host Ruby command is required.

**Acceptance Scenarios**:

1. **Given** a new workspace, **When** `after_create` runs, **Then** the existing master clone command is followed by dependency installation through `bin/dev`.
2. **Given** an existing workspace, **When** `before_run` runs, **Then** it checks dependencies through Docker and installs missing dependencies through the same service.
3. **Given** Codex launches, **When** its command and settings are inspected, **Then** it remains a host process with its existing arguments and approval/sandbox settings, without host rbenv initialisation.
4. **Given** initial Ruby compilation is required, **When** a workspace hook runs, **Then** its timeout allows fifteen minutes for setup.
5. **Given** a workspace is removed, **When** `before_remove` runs, **Then** it stops that checkout's development service while retaining cached Ruby versions.

### User Story 4 - Reuse one development session (Priority: P1)

As a developer, I can build the toolchain once and use one running container for coding, RSpec, and CLI checks.

**Independent Test**: Record the container and image IDs, run repeated commands and a shell containing direct RSpec and CLI commands, edit a mounted source file, and verify that the same IDs are retained and build output is absent.

**Acceptance Scenarios**:

1. **Given** the toolchain image exists and the development service is running, **When** commands or new shells run through `bin/dev`, **Then** they execute in the same container without an image build.
2. **Given** an open development shell, **When** the developer runs RSpec and CLI checks directly, **Then** both work without another host-side `bin/dev` invocation.
3. **Given** source code is edited in the mounted checkout, **When** the same container runs it again, **Then** the change is visible without a rebuild or container recreation.
4. **Given** the toolchain image is missing or its build inputs change, **When** the environment starts, **Then** it builds the required image once and completes runtime setup before executing an ordinary development command or opening a shell.
5. **Given** an explicit `bin/dev build`, **When** the build succeeds, **Then** the service is recreated with the rebuilt image and retains its Ruby storage.
6. **Given** runtime initialisation fails, **When** an ordinary command runs, **Then** it fails with the initialisation output without executing the requested command, while rbenv management remains accessible to repair the project setup.

## Edge Cases

- Ruby and gem installations persist across containers but remain isolated between checkout-specific Compose projects.
- A native host gem directory is never mounted into the Linux runtime.
- No GitHub token, host home directory, Docker socket, or local SDK configuration is copied or mounted into the development container.
- Generated files must remain writable by the host developer, including on Linux.
- Missing Docker access, unavailable downloads, build failures, and command failures must be reported rather than treated as success.
- Existing full-project coverage and application test gaps remain required gates and must be reported honestly.

## Requirements

- **FR-001**: Provide a pinned Linux toolchain image with rbenv and ruby-build, running development commands as a non-root user.
- **FR-002**: Provide `bin/dev` for containerised commands and an interactive shell, with argument and exit-status preservation.
- **FR-003**: Install and select Ruby from `.ruby-version` inside Docker and allow explicit rbenv management commands before project setup succeeds.
- **FR-004**: Resolve and install Bundler from `Gemfile.lock` without hard-coded Ruby or Bundler versions in shared shell commands.
- **FR-005**: Persist Ruby versions and their gems across disposable containers without sharing native host gem installations.
- **FR-006**: Support `rbenv install`, project selection with `rbenv local`, and interactive selection with `rbenv shell` inside Docker.
- **FR-007**: Route initial and resumed Symphony dependency setup through Docker and allow fifteen minutes for first-time setup.
- **FR-008**: Preserve the master clone target, tracker, polling, concurrency, and Codex arguments and policies; keep Symphony and Codex on the host.
- **FR-009**: Document Docker prerequisites, setup, RSpec, shell/version management, persistent storage, and container-based agent runtime instructions.
- **FR-010**: Avoid host-specific SDK settings and credentials in the image and retain host-writeable generated files.
- **FR-011**: Reuse a running development container for commands and interactive shells; do not build an image for ordinary repeated commands.
- **FR-012**: Build only for a missing or changed toolchain image or an explicit request, and require successful Ruby/Bundler initialisation before executing ordinary development commands or shells.
- **FR-013**: Expose live source edits to the running container, provide startup logs, and retain Ruby storage when explicitly rebuilding or stopping the service.

## Success Criteria

- **SC-001**: The real image builds and native dependencies install and load on Linux without a host SDK override.
- **SC-002**: Two real Ruby versions can be installed and selected with rbenv inside Docker and persist across containers.
- **SC-003**: Full and related isolated RSpec runs produce fresh, independently inspected results; existing unmet coverage gates prevent an unqualified PASS.
- **SC-004**: Coding checks, direct RSpec, and CLI validation retain the same container and image IDs across repeated commands without build output.

## Assumptions

- Docker Engine and Docker Compose are available to the developer and to the host Codex process.
- Initial Ruby compilation and package downloads require network access and may take several minutes.
- Each project includes `.ruby-version` and the development tooling files.
- Existing application verification work is tracked in issues #17 and #21; this migration does not weaken its gates or change production Ruby behaviour.
