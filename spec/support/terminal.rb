# frozen_string_literal: true

require 'stringio'
require 'tempfile'
require 'timeout'
require 'fileutils'

RSpec.shared_context 'terminal input' do
  let(:terminal_output) { StringIO.new }

  def with_terminal(keys)
    stdin, stdout = $stdin, $stdout
    directory = File.expand_path('../../tmp', __dir__)
    FileUtils.mkdir_p(directory)

    IO.pipe do |input, keyboard|
      keyboard.write(keys)
      keyboard.close

      Tempfile.create('gnav-terminal-', directory) do |display|
        display.set_encoding(Encoding::UTF_8)
        $stdin = input
        $stdout = display
        Timeout.timeout(5) { yield }
      ensure
        display.rewind
        terminal_output.write(display.read)
      end
    end
  ensure
    $stdin, $stdout = stdin, stdout
  end

  def run_prompt(keys, &action)
    with_terminal(keys, &action)
  rescue SystemExit => error
    raise unless error.success?

    error.status
  end
end
