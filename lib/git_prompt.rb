# frozen_string_literal: true

require 'git'
require 'tty-font'
require 'tty-prompt'
require 'logger'
require_relative './treeish'
require_relative './monkey_patches/tty/prompt'

class GitPrompt
  SELECT_OPTIONS_PER_PAGE = 10
  GREETINGS = { 'w' => 'Hello World!!', 'h' => 'Hello' }.freeze

  attr_reader :git, :branch, :tag, :prompt, :logger

  def initialize(git: nil)
    @git = git || Git.open(Dir.pwd)
    @branch = Treeish::Branch.new(git: git)
    @tag = Treeish::Tag.new(git: git)

    create_prompt
    define_key_events
    display_select(:branch, branch.recents)
  end

  private

  def define_key_events
    prompt.on(:keypress) do |event|
      if event.value == 'q'
        puts ''
        exit
      end

      # move up/down in the list

      if event.value == 'j'
        prompt.trigger(:keydown)
      end

      if event.value == 'k'
        prompt.trigger(:keyup)
      end

      # Select a mode

      if event.value == 'b'
        prompt.clear!(@menu_message.lines.count)
        display_select(:branch, branch.recents)
      end

      if event.value == 't'
        prompt.clear!(@menu_message.lines.count)
        display_select(:tag, tag.recents)
      end

      if (greeting = @greetings[event.value])
        @menu_message[0, @greeting.length] = greeting
        @greeting = greeting
      end
    end
  end

  def create_prompt
    @prompt = TTY::Prompt.new(quiet: false)
    font = TTY::Font.new(:doom)
    @greetings = GREETINGS.transform_values do |text|
      banner = font.write(text).chomp
      banner = prompt.decorate(banner, :bright_yellow, :on_blue) if prompt.tty?
      "#{banner}\n"
    end
  end

  def display_select(treeish_type, treeishes)
    @greeting = ''
    @menu_message = prompt.decorate("Select #{treeish_type.to_s.capitalize} > ", :green)
    @menu_message += <<~MSG.chomp
      [b] branch view [t] tag view [w] greeting [h] hello
      j: down, k: up, q: quit, Enter: choose #{treeish_type}
    MSG

    if treeishes.size > 0
      prompt.select(@menu_message, filter: false, per_page: SELECT_OPTIONS_PER_PAGE) do |menu|
        treeishes.each do |treeish|
          menu.choice(treeish[:name], -> { checkout(treeish[:value]) })
        end
      end
    else
      prompt.ok 'No tags were found'
    end
  rescue TTY::Reader::InputInterrupt => e
    # exit automatically
  end

  def checkout(treeish_name)
    git.checkout(treeish_name)
    exit
  rescue Git::GitExecuteError => e
    prompt.error(e.message)
  end
end
