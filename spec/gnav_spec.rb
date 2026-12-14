# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GNav do
  include_context 'a Git repository'
  include_context 'terminal input'

  describe '.run' do
    it 'displays the branch selector for the current repository' do
      run_prompt('q') { described_class.run }

      expect(terminal_output.string).to include('Select Branch >', '* main')
    end
  end
end
