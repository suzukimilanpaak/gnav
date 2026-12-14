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
