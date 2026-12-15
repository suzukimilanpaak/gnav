# frozen_string_literal: true

module GNav
  module Launcher
    def self.setup(executable)
      # A RubyGems wrapper activates the installed gem before loading the executable.
      return unless $PROGRAM_NAME == executable

      ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../../Gemfile', __dir__)
      require 'bundler/setup'
    end
  end
end
