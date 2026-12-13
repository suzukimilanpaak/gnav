# Ruby runtime requirement

This project currently works only with Ruby 2.7.x because of an unresolved bug.
Until the bug is fixed, select an installed Ruby 2.7.x patch version with `rbenv shell` before running Ruby, Bundler, Rake, or RSpec commands in each shell session.
Use Ruby 2.7.8, for example:

```sh
rbenv shell 2.7.8
ruby --version
```

Confirm that the selected version is Ruby 2.7.x before continuing.
