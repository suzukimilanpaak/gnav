# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'bin/release/gnav' do
  let(:executable) { File.expand_path('../../../bin/release/gnav', __dir__) }

  context 'when invoked directly from the checkout' do
    let(:bundle_path) { File.join(Dir.pwd, 'bundle') }
    let(:ruby_bundle_path) { File.join(bundle_path, 'ruby', RbConfig::CONFIG.fetch('ruby_version')) }
    let(:gem_home) { File.join(Dir.pwd, 'gems') }
    let(:environment) do
      ENV.keys.grep(/\ABUNDLE_/).to_h { |key| [key, nil] }.merge(
        'BUNDLE_IGNORE_CONFIG' => '1',
        'BUNDLE_PATH' => bundle_path,
        'GEM_HOME' => gem_home,
        'GEM_PATH' => gem_home,
        'RUBYLIB' => nil,
        'RUBYOPT' => nil,
        'GIT_CEILING_DIRECTORIES' => File.dirname(Dir.pwd)
      )
    end

    before do
      FileUtils.mkdir_p(File.dirname(ruby_bundle_path))
      File.symlink(Bundler.bundle_path, ruby_bundle_path)
    end

    context 'inside a Git repository' do
      include_context 'a Git repository'

      it 'opens the branch selector with the checkout dependencies installed in a private bundle' do
        output, status = Open3.capture2e(environment, RbConfig.ruby, '-W0', executable, stdin_data: 'q')

        expect(output: output, exit_status: status.exitstatus).to match(
          output: a_string_including('Select Branch >', '* main'),
          exit_status: 0
        )
      end
    end

    context 'outside a Git repository' do
      include_context 'a temporary directory'

      it 'prints the version using the checkout bundle' do
        output, status = Open3.capture2e(environment, RbConfig.ruby, '-W0', executable, '--version')

        expect([output.strip, status.exitstatus]).to eq([%{gnav version "#{GNav.version}"}, 0])
      end
    end
  end

  context 'inside a Git repository' do
    include_context 'a Git repository'
    include_context 'terminal input'

    it 'opens the branch selector from the executable' do
      run_prompt('q') { load executable }

      expect(terminal_output.string).to include('Select Branch >', '* main')
    end

    context 'when the executable is the main program' do
      let(:bundle_gemfile) { nil }

      around do |example|
        original_program_name = $PROGRAM_NAME
        original_gemfile = ENV['BUNDLE_GEMFILE']
        $PROGRAM_NAME = executable
        ENV['BUNDLE_GEMFILE'] = bundle_gemfile
        example.run
      ensure
        $PROGRAM_NAME = original_program_name
        ENV['BUNDLE_GEMFILE'] = original_gemfile
      end

      before { run_prompt('q') { load executable } }

      it 'selects the checkout Gemfile by default' do
        expect(ENV['BUNDLE_GEMFILE']).to eq(File.expand_path('../../../Gemfile', __dir__))
      end

      context 'with a Gemfile supplied by the caller' do
        let(:bundle_gemfile) { File.join(Dir.pwd, 'Gemfile') }

        it 'preserves the caller’s Gemfile' do
          expect(ENV['BUNDLE_GEMFILE']).to eq(bundle_gemfile)
        end
      end
    end

    context 'with another branch' do
      before do
        git('checkout', '--quiet', '-b', 'topic')
        commit('Topic commit', 'Topic contents', '2023-01-02T12:00:00Z')
      end

      it 'checks out the branch selected from the executable' do
        run_prompt("j\n") { load executable }

        expect(git('branch', '--show-current')).to eq('main')
      end
    end
  end

  context 'outside a Git repository' do
    include_context 'a temporary directory'

    let(:environment) { { 'GIT_CEILING_DIRECTORIES' => File.dirname(Dir.pwd) } }

    it 'prints the version and exits successfully when invoked with --version' do
      output, status = Open3.capture2(environment, RbConfig.ruby, executable, '--version')

      expect([output.strip, status.exitstatus]).to eq([%{gnav version "#{GNav.version}"}, 0])
    end
  end
end
