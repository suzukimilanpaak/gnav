# Ruby runtime requirement

This project currently works only with Ruby 2.7.x because of an unresolved bug.
The project's `.ruby-version` selects Ruby 2.7.8 until the bug is fixed.
Before running Ruby, Bundler, Rake, or RSpec commands in each shell session, select the project's installed Ruby version with `rbenv shell`.
Use the following initialisation in interactive and non-interactive shells:

```sh
export PATH="$HOME/.rbenv/bin:$HOME/.rbenv/shims:$PATH"
eval "$(rbenv init - --no-rehash sh)"
unset RBENV_VERSION BUNDLER_VERSION
project_ruby="$(rbenv version-name)"
rbenv shell "$project_ruby"
ruby --version
bundle --version
```

Confirm that the selected version is Ruby 2.7.8 and Bundler is 2.1.4 before continuing.
For Bash or Zsh sessions, replace the final `sh` argument to `rbenv init` with `bash` or `zsh` respectively.
The `--no-rehash` option avoids rewriting shared shims when concurrent agents initialise their shells.

Keep runtime versions in the target project: `.ruby-version` selects Ruby and the `BUNDLED WITH` section of `Gemfile.lock` specifies Bundler.
Clearing inherited `RBENV_VERSION` and `BUNDLER_VERSION` prevents a parent shell's project selection from overriding those files.
Run Bundler from the target project directory so RubyGems can use its lockfile when selecting an installed Bundler.
GNav currently records Bundler 2.1.4; do not hard-code that version in reusable workflow commands.

```sh
bundle install
bundle exec rspec
```

rbenv and the Ruby and Bundler versions specified by each target project must already be installed on its worker host.
An installed Bundler in another Ruby environment does not make it available to the selected Ruby.

Symphony runs workspace hooks and the Codex app-server in separate processes.
`WORKFLOW.md` initialises the runtime independently in `after_create`, `before_run`, and `codex.command`; an `export` in one hook does not configure later processes.
The `after_create` hook clones and installs a new workspace, while `before_run` checks dependencies and installs any missing gems before each agent attempt, including attempts in existing workspaces.
The Codex launch environment exports the selected `RBENV_VERSION` and the shim path for child commands, but each new shell must still follow the initialisation above because shell startup files may change `PATH`.
