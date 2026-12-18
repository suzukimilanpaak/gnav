# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TTY::Prompt do
  include_context 'terminal input'

  it 'clears space for the branch or tag options and both instruction lines' do
    with_terminal('') { described_class.new.clear! }

    expect(terminal_output.string).to eq(TTY::Cursor.clear_lines(12, :up))
  end

  it 'also clears the greeting rows when they are part of the menu message' do
    with_terminal('') { described_class.new.clear!(6) }

    expect(terminal_output.string).to eq(TTY::Cursor.clear_lines(16, :up))
  end
end
