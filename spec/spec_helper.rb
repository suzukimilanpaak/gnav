# frozen_string_literal: true

require_relative 'support/coverage'

require 'bundler/setup'
# Bundler can load the version before the RSpec helper starts coverage.
load File.expand_path('../lib/gnav/version.rb', __dir__)

# GNav parses its command-line options on load, so keep RSpec's options separate.
rspec_arguments = ARGV.dup
begin
  ARGV.clear
  require 'gnav'
ensure
  ARGV.replace(rspec_arguments)
end

require_relative 'support/git_repository'
require_relative 'support/terminal'

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  # Expose `describe` globally
  config.expose_dsl_globally = true
  config.reporter.register_listener(ProjectCoverage, :dump_summary)

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
