# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TTY::Prompt do
  include_context 'terminal input'

  it 'clears space for the branch or tag options and both instruction lines' do
    with_terminal('') { described_class.new.clear! }

    expect(terminal_output.string).to eq(TTY::Cursor.clear_lines(12, :up))
  end
end
