# frozen_string_literal: true

require 'spec_helper'
require 'rake'

RSpec.describe 'Development entry points' do
  let(:root) { File.expand_path('..', __dir__) }

  describe 'Gemfile' do
    let(:dsl) { Bundler::Dsl.new }

    around do |example|
      # The Ruby coverage API cannot instrument Bundler's instance_eval on the supported Rubies.
      # Load the file as Ruby and forward its declarations to the real Bundler DSL.
      receiver = TOPLEVEL_BINDING.receiver.singleton_class
      declarations = %i[source gemspec group gem]
      declarations.each do |name|
        builder = dsl
        receiver.define_method(name) { |*args, &block| builder.public_send(name, *args, &block) }
      end

      example.run
    ensure
      declarations.each { |name| receiver.remove_method(name) }
    end

    before { Dir.chdir(root) { load File.join(root, 'Gemfile') } }

    it 'declares GNav and RSpec to Bundler' do
      expect(dsl.dependencies.map(&:name)).to include('gnav', 'rspec')
    end

    it 'makes IRB available for the developer console' do
      expect(
        dsl.dependencies.map(&:name)
      ).to include('irb')
    end
  end

  describe 'gnav.gemspec' do
    let(:gemspec) { File.join(root, 'gnav.gemspec') }

    before { load gemspec }

    it 'declares the gnav executable to RubyGems' do
      expect(Gem::Specification.load(gemspec).executables).to eq(['gnav'])
    end

    it 'declares the standard libraries required by its runtime dependencies' do
      expect(
        Gem::Specification.load(gemspec).runtime_dependencies.map(&:name)
      ).to include('logger', 'ostruct')
    end
  end

  describe 'Rakefile' do
    around { |example| Rake.with_application { example.run } }

    before { load File.join(root, 'Rakefile') }

    it 'runs the spec task by default' do
      expect(Rake::Task[:default].prerequisites).to eq(['spec'])
    end
  end

  describe 'bin/console' do
    include_context 'a Git repository'
    include_context 'terminal input'

    let(:script) { File.expand_path('console_input.rb') }

    around do |example|
      arguments, program, sync = ARGV.dup, $PROGRAM_NAME, STDOUT.sync
      example.run
    ensure
      ARGV.replace(arguments)
      $PROGRAM_NAME = program
      STDOUT.sync = sync
    end

    before do
      File.write(script, 'puts "GNav #{GNav.version}"')
      ARGV.replace(['-f', script])
    end

    it 'starts IRB with the GNav library available' do
      with_terminal('') { load File.join(root, 'bin/console') }

      expect(terminal_output.string).to include("GNav #{GNav.version}")
    end
  end
end
