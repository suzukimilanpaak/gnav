# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'bin/release/gnav' do
  let(:checkout) { File.expand_path('../../..', __dir__) }
  let(:executable) { File.expand_path('../../../bin/release/gnav', __dir__) }
  let(:unbundled_environment) do
    ENV.keys.grep(/\ABUNDLER?_/).to_h { |key| [key, nil] }.merge(
      'RUBYLIB' => nil,
      'RUBYOPT' => nil
    )
  end

  context 'when invoked directly from the checkout' do
    let(:bundle_path) { File.join(Dir.pwd, 'bundle') }
    let(:ruby_bundle_path) { File.join(bundle_path, 'ruby', RbConfig::CONFIG.fetch('ruby_version')) }
    let(:gem_home) { File.join(Dir.pwd, 'gems') }
    let(:environment) do
      unbundled_environment.merge(
        'BUNDLE_IGNORE_CONFIG' => '1',
        'BUNDLE_PATH' => bundle_path,
        'GEM_HOME' => gem_home,
        'GEM_PATH' => gem_home,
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

      context 'with a tag' do
        let(:greeting) { TTY::Font.new(:doom).write('Hello World!!').chomp }
        let(:hello) { TTY::Font.new(:doom).write('Hello').chomp }

        before { git('tag', 'v1.0.0') }

        it 'renders the greeting and still accepts the tag and branch shortcuts' do
          output, status = Open3.capture2e(environment, RbConfig.ruby, '-W0', executable, stdin_data: 'wtbq')

          expect(output: output.force_encoding(Encoding::UTF_8), exit_status: status.exitstatus).to match(
            output: /#{Regexp.escape(greeting)}\nSelect Branch > .*Select Tag > .*v1\.0\.0.*Select Branch > /m,
            exit_status: 0
          )
        end

        it 'shows Hello from the h key and continues to accept the menu and quit keys' do
          output, status = Open3.capture2e(environment, RbConfig.ruby, '-W0', executable, stdin_data: 'hthwbq')

          expect(output: output.force_encoding(Encoding::UTF_8), exit_status: status.exitstatus).to match(
            output: /#{Regexp.escape(hello)}\nSelect Branch > .*#{Regexp.escape(hello)}\nSelect Tag > .*#{Regexp.escape(greeting)}\nSelect Tag > .*v1\.0\.0.*Select Branch > /m,
            exit_status: 0
          )
        end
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

  context 'when launched through the installed RubyGems wrapper' do
    include_context 'a Git repository'

    let(:package) { File.join(Dir.pwd, 'gnav.gem') }
    let(:installation) { File.join(Dir.pwd, 'gems') }
    let(:wrapper) { File.join(installation, 'bin', 'gnav') }
    let(:environment) do
      unbundled_environment.merge(
        'BUNDLE_IGNORE_CONFIG' => '1',
        'BUNDLE_PATH' => File.join(Dir.pwd, 'empty-bundle'),
        'GEM_HOME' => installation,
        'GEM_PATH' => [installation, Bundler.bundle_path].join(File::PATH_SEPARATOR)
      )
    end

    before do
      git('checkout', '--quiet', '-b', 'topic')
      commit('Topic commit', 'Topic contents', '2023-01-02T12:00:00Z')
      gem_command('build', 'gnav.gemspec', '--output', package, chdir: checkout)
      gem_command('install', '--local', '--ignore-dependencies', '--no-document', '--install-dir', installation, package)
    end

    def gem_command(*arguments, **options)
      output, status = Open3.capture2e(unbundled_environment, RbConfig.ruby, '-S', 'gem', *arguments, **options)
      raise "gem #{arguments.first} failed: #{output}" unless status.success?
    end

    it 'checks out the selected branch without invoking Bundler' do
      output, status = Open3.capture2e(environment, RbConfig.ruby, '-W0', wrapper, stdin_data: "j\n")
      raise "Installed GNav failed: #{output}" unless status.success?

      expect(git('branch', '--show-current')).to eq('main')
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
