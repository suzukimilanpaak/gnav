# frozen_string_literal: true

require 'spec_helper'
require 'pty'

RSpec.describe GitPrompt do
  include_context 'a Git repository'
  include_context 'terminal input'

  describe 'the branch menu' do
    before do
      git('checkout', '--quiet', '-b', 'topic')
      commit('Topic commit', 'Topic contents', '2023-01-02T12:00:00Z')
    end

    it 'opens in branch mode and marks the checked-out branch' do
      run_prompt('q') { described_class.new }

      expect(terminal_output.string).to match(/Select Branch > .*\n.*\n.*\* topic/)
    end

    it 'moves down with j and checks out the selected branch with Enter' do
      run_prompt("j\n") { described_class.new }

      expect(git('branch', '--show-current')).to eq('main')
    end

    it 'moves up with k and checks out the selected branch with Enter' do
      run_prompt("jk\n") { described_class.new }

      expect(git('branch', '--show-current')).to eq('topic')
    end

    it 'quits successfully with q' do
      expect(run_prompt('q') { described_class.new }).to eq(0)
    end

    it 'returns from the prompt on Ctrl+C' do
      expect(with_terminal("\u0003") { described_class.new }).to be_a(described_class)
    end

    context 'when closing the selector without a choice' do
      let!(:original_head) { git('rev-parse', 'HEAD') }

      it 'keeps HEAD unchanged on q' do
        run_prompt('q') { described_class.new }

        expect(git('rev-parse', 'HEAD')).to eq(original_head)
      end

      it 'keeps HEAD unchanged on Ctrl+C' do
        with_terminal("\u0003") { described_class.new }

        expect(git('rev-parse', 'HEAD')).to eq(original_head)
      end
    end

    context 'when local edits would be overwritten by checkout' do
      before { File.write('notes.txt', 'Uncommitted changes') }

      it 'reports the Git checkout error' do
        with_terminal("j\n") { described_class.new }

        expect(terminal_output.string).to include('Your local changes to the following files would be overwritten by checkout')
      end

      it 'leaves the current branch checked out' do
        with_terminal("j\n") { described_class.new }

        expect(git('branch', '--show-current')).to eq('topic')
      end
    end
  end

  describe 'the greeting hotkey' do
    let(:greeting) { TTY::Font.new(:doom).write('Hello World!!').chomp }

    before do
      git('tag', 'v1.0.0')
      git('checkout', '--quiet', '-b', 'topic')
      commit('Topic commit', 'Topic contents', '2023-01-02T12:00:00Z')
    end

    it 'advertises the greeting alongside the branch and tag shortcuts' do
      run_prompt('q') { described_class.new }

      expect(terminal_output.string).to include('[b] branch view [t] tag view [w] greeting [h] hello')
    end

    it 'keeps the greeting hidden until w is pressed' do
      run_prompt('q') { described_class.new }

      expect(terminal_output.string).not_to include(greeting)
    end

    it 'renders the larger Doom greeting above the branch selector when output is redirected' do
      run_prompt('wq') { described_class.new }

      expect(terminal_output.string).to include("#{greeting}\nSelect Branch >")
    end

    it 'fills eight rows of 64 columns above the branch selector' do
      run_prompt('wq') { described_class.new }
      banner = terminal_output.string[/\e\[1G([^\e]+)\nSelect Branch >/, 1]

      expect(banner.lines.map { |row| row.chomp.length }).to eq([64] * 8)
    end

    context 'in a colour-capable terminal' do
      let(:terminal_environment) { { 'TERM' => 'xterm', 'NO_COLOR' => nil } }
      let(:keys) { 'wq' }
      let(:display) do
        original_colour_output = TTY::Color.output
        PTY.open do |reader, writer|
          TTY::Color.output = writer
          run_prompt(keys) do
            $stdout = writer
            described_class.new
          end
          writer.flush
          reader.read_nonblock(16_384).force_encoding(Encoding::UTF_8).gsub("\r\n", "\n")
        end
      ensure
        TTY::Color.output = original_colour_output
      end

      around do |example|
        original_environment = terminal_environment.keys.to_h { |key| [key, ENV[key]] }
        ENV.update(terminal_environment)
        example.run
      ensure
        ENV.update(original_environment)
      end

      it 'shows yellow lettering on a blue background and resets the style before the selector' do
        expect(display).to include("\e[93;44m#{greeting}\e[0m\n\e[32mSelect Branch >")
      end

      context 'when NO_COLOR is set' do
        let(:terminal_environment) { super().merge('NO_COLOR' => '1') }

        it 'shows the same larger lettering without colour' do
          expect(display).to include("#{greeting}\nSelect Branch >")
        end
      end

      context 'when h is pressed in the tag selector' do
        let(:keys) { 'thq' }
        let(:greeting) { TTY::Font.new(:doom).write('Hello').chomp }

        it 'shows yellow Doom lettering on blue and restores the tag selector styling' do
          expect(display).to include("\e[93;44m#{greeting}\e[0m\n\e[32mSelect Tag >")
        end

        context 'when NO_COLOR is set' do
          let(:terminal_environment) { super().merge('NO_COLOR' => '1') }

          it 'keeps the Doom lettering and omits the banner colour' do
            expect(display).to include("#{greeting}\nSelect Tag >")
          end
        end
      end
    end

    it 'keeps the highlighted branch selected after displaying the greeting' do
      run_prompt("jw\n") { described_class.new }

      expect(git('branch', '--show-current')).to eq('main')
    end

    it 'opens the tag and branch selectors after displaying the greeting' do
      run_prompt('wtbq') { described_class.new }

      expect(terminal_output.string).to match(/#{Regexp.escape(greeting)}\nSelect Branch > .*Select Tag > .*v1\.0\.0.*Select Branch > /m)
    end

    it 'renders one banner per redraw when w is pressed twice in the tag selector' do
      run_prompt('twwq') { described_class.new }

      expect(terminal_output.string.scan(/#{Regexp.escape(greeting)}\n(?:Select Tag >)?/)).to eq(
        ["#{greeting}\nSelect Tag >", "#{greeting}\nSelect Tag >"]
      )
    end
  end

  describe 'the Hello hotkey' do
    let(:hello) { TTY::Font.new(:doom).write('Hello').chomp }
    let(:hello_world) { TTY::Font.new(:doom).write('Hello World!!').chomp }

    before do
      git('tag', 'v1.0.0')
      git('checkout', '--quiet', '-b', 'topic')
      commit('Topic commit', 'Topic contents', '2023-01-02T12:00:00Z')
    end

    it 'keeps Hello hidden when the selectors open' do
      run_prompt('tq') { described_class.new }

      expect(terminal_output.string).not_to include(hello)
    end

    it 'shows the h hint in the tag selector' do
      run_prompt('tq') { described_class.new }

      expect(terminal_output.string).to match(/Select Tag > .*\[w\] greeting \[h\] hello/)
    end

    it 'renders Hello in Doom lettering above the branch selector with redirected output' do
      run_prompt('hq') { described_class.new }

      expect(terminal_output.string).to include("#{hello}\nSelect Branch >")
    end

    it 'checks out the highlighted branch after h displays Hello' do
      run_prompt("jh\n") { described_class.new }

      expect(git('branch', '--show-current')).to eq('main')
    end

    it 'shows one banner per tag redraw when h repeats and alternates with w' do
      run_prompt('thhwhbq') { described_class.new }
      banners = terminal_output.string.scan(/(?:#{Regexp.escape(hello)}|#{Regexp.escape(hello_world)})\n(?:Select Tag >)?/)

      expect(banners).to eq([hello, hello, hello_world, hello].map { |banner| "#{banner}\nSelect Tag >" })
    end
  end

  describe 'switching menus' do
    context 'when the repository has a tag' do
      before do
        git('tag', 'v1.0.0')
        commit('Later commit', 'Later contents', '2023-01-02T12:00:00Z')
      end

      it 'shows tags when t is pressed and returns to branches when b is pressed' do
        run_prompt('tbq') { described_class.new }

        expect(terminal_output.string).to match(/Select Branch > .*Select Tag > .*v1\.0\.0.*Select Branch > /m)
      end

      it 'checks out a tag when Enter is pressed in the tag menu' do
        run_prompt("t\n") { described_class.new(git: Git.open(Dir.pwd)) }

        expect(git('rev-parse', 'HEAD')).to eq(git('rev-parse', 'v1.0.0'))
      end
    end

    it 'reports that there are no tags when t is pressed in an untagged repository' do
      run_prompt('tq') { described_class.new }

      expect(terminal_output.string).to include('No tags were found')
    end
  end
end
