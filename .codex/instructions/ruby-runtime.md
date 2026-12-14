# Ruby development runtime

Run Ruby, Bundler, Rake, and RSpec inside the running Linux Docker development service.
Use `bin/dev` once to enter its shell, then invoke ordinary commands directly; host-side automation can use `bin/dev <command>` to execute commands in that same container.
Symphony and Codex remain on the host and require access to Docker Engine and Docker Compose.
No host Ruby, rbenv, macOS SDK override, or machine-specific compiler path is required for this workflow.

```sh
bin/setup
bin/dev
```

Inside that shell, coding checks and tests share the same environment:

```sh
ruby --version
bundle --version
bundle exec rspec
```

The container includes rbenv and ruby-build.
Before opening a development shell or executing an ordinary host-side command, its entrypoint initialises rbenv, installs the project's `.ruby-version` if necessary, and selects it with `rbenv shell`.
It installs a missing Bundler version from the `BUNDLED WITH` section of the project's `Gemfile.lock`.
Keep version numbers in those project files rather than reusable workflow commands.
GNav currently selects Ruby 2.7.8 and Bundler 2.4.22; keep GNav on Ruby 2.7.x until its compatibility bug is fixed.

Use rbenv inside Docker to install or select another version:

```sh
bin/dev rbenv versions
bin/dev rbenv install 2.7.5
bin/dev rbenv local 2.7.5
```

`rbenv local` updates `.ruby-version` in the mounted checkout, so use it only when changing that project's intended version.
Commands beginning with `rbenv` bypass automatic project setup so a missing version can be installed even when `.ruby-version` already references it.

Run `bin/dev` to open an interactive Bash session with rbenv shell integration:

```sh
rbenv shell 2.7.5
ruby --version
```

The development service stays running after commands and shells exit, and subsequent commands reuse its container and image.
`bin/dev up` starts the container without opening a shell; Ruby and Bundler initialisation completes before an ordinary development command or shell runs.
The idle service itself does not initialise the project, keeping rbenv management available even when the project version needs correction or installation.
Builds occur only for a missing or changed toolchain image or an explicit `bin/dev build`; the explicit build command recreates the running container.
The selected Ruby and its gems also live in a persistent Compose volume owned by the development user.
The Compose project name includes a checksum of the checkout path, keeping separate checkouts' Ruby storage isolated even when their directory names match; no macOS-native gems are reused in Linux.
Use `bin/dev config` to inspect the resolved project and `bin/dev down` to stop it without deleting installed versions.
Use `bin/dev logs` to inspect service startup output; Ruby and Bundler initialisation errors appear in the output of the development command that attempted them.
`bin/dev down --volumes` deletes this checkout's cached Ruby versions and gems.
Containers run as a non-root user with the host user's numeric identity so generated files remain writable on the host.
The image build context includes only the Dockerfile and entrypoint; host credentials, source files, and build outputs are not baked into the image.

`after_create` and `before_run` in `WORKFLOW.md` use `bin/dev` to install or check dependencies in new and existing workspaces respectively.
The hook timeout allows up to fifteen minutes for initial Ruby compilation and dependency installation.
Codex launch does not initialise host rbenv; agent Ruby commands must run inside the development shell or through `bin/dev <command>`.
