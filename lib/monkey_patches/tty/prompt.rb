# frozen_string_literal: true

require_relative '../../git_prompt.rb'

module TTY
  # original - https://github.com/piotrmurach/tty-prompt/blob/master/lib/tty/prompt.rb
  class Prompt
    # :nocov:
    def clear!(message_lines = 2)
      print(TTY::Cursor.clear_lines(GitPrompt::SELECT_OPTIONS_PER_PAGE + message_lines, :up))
    end
    # :nocov:
  end
end
