# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'bin/release/gnav' do
  let(:executable) { File.expand_path('../../../bin/release/gnav', __dir__) }

  context 'inside a Git repository' do
    include_context 'a Git repository'
    include_context 'terminal input'

    it 'opens the branch selector from the executable' do
      run_prompt('q') { load executable }

      expect(terminal_output.string).to include('Select Branch >', '* main')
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
