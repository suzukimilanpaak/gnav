<img src='assets/gnav_theme.jpeg' width="260" alt='Gnav theme' />

# GNav

`gnav` is a simple command line tool for interactively checking out a git tag or branch.

<img src='assets/demo.gif' width='600' alt='Demonstration' />


## Installation

### Install Ruby

#### Homebrew(Mac)
```shell
$ brew install ruby
```


### apt (Debian or Ubuntu)
```shell
$ sudo apt-get install ruby-full
```


## Install gnav

```shell
$ gem install gnav
```


## Usage

```shell
$ gnav
```


## Development

Install Docker Engine or Docker Desktop with Docker Compose, then run:

```sh
bin/setup
bin/dev
```

Ruby, Bundler, and native gems run in Linux containers, so development does not require a host Ruby installation or a macOS SDK override.
The first command builds the development image and installs the Ruby version from `.ruby-version` with rbenv.
Bundler uses the version recorded in `Gemfile.lock`.
One development container stays running for this checkout; subsequent commands reuse it without rebuilding the image or creating another container.
Installed Ruby versions and gems also persist in a Compose volume when the container is stopped or recreated.

Run `bin/dev` once to enter the running container, then use ordinary Ruby commands for development:

```sh
bundle exec rspec
bundle exec bin/console
```

Edit code with your host editor; the mounted checkout makes those changes available immediately inside the same container.
You can also invoke individual commands from the host:

```sh
bin/dev ruby --version
bin/dev rbenv versions
bin/dev rbenv install 2.7.5
bin/dev rbenv local 2.7.5
bin/dev bundle exec bin/console
```

`rbenv local` updates the project's `.ruby-version` in the mounted checkout.
Inside the interactive session, `rbenv shell 2.7.5` changes Ruby for that shell without changing the project file.
Keep GNav on Ruby 2.7.x until its compatibility bug is fixed.

Symphony and Codex remain on the host and use the same `bin/dev` commands for Ruby work.
The first Ruby installation may take several minutes; later sessions and commands reuse the running container and installed versions.
Use `bin/dev up` to start the environment without opening a shell.
Images are built only when the toolchain image is missing, its Dockerfile or entrypoint changes, or you explicitly request `bin/dev build`.
`bin/dev build` rebuilds the image and recreates the development container; run it when you intend to replace the running environment.
The Compose project name includes a checksum of the checkout path so different checkouts have separate Ruby storage, even when their directory names match.
Use `bin/dev config` to inspect this checkout's resolved Compose configuration.
Use `bin/dev logs` to inspect startup output.
Ruby and Bundler initialisation errors appear in the output of the command that attempted them.
`bin/dev down` retains installed versions; `bin/dev down --volumes` deletes this checkout's cached Ruby versions and gems.

To install this gem into the development Ruby, run `bin/dev bundle exec rake install`.
To release a new version, configure the maintainer credentials in the development environment, update the version number in `version.rb`, and run `bin/dev bundle exec rake release`, which creates a git tag, pushes commits and tags, and publishes the `.gem` file to [rubygems.org](https://rubygems.org).


## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/suzukimilanpaak/gnav. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/suzukimilanpaak/gnav/blob/master/CODE_OF_CONDUCT.md).


## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the GNav project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/suzukimilanpaak/gnav/blob/master/CODE_OF_CONDUCT.md).
