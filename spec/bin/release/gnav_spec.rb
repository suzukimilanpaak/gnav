# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'bin/release/gnav' do
  include_context 'a Git repository'
  include_context 'terminal input'

  let(:executable) { File.expand_path('../../../bin/release/gnav', __dir__) }

  it 'opens the branch selector from the executable in a Git repository' do
    run_prompt('q') { load executable }

    expect(terminal_output.string).to include('Select Branch >', '* main')
  end

  it 'prints the version when invoked with --version' do
    output, status = Open3.capture2(RbConfig.ruby, executable, '--version')

    expect([output.strip, status.exitstatus]).to eq([%{gnav version "#{GNav.version}"}, 0])
  end
end
