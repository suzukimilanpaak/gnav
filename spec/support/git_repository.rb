# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

RSpec.shared_context 'a temporary directory' do
  around do |example|
    parent = File.expand_path('../../tmp', __dir__)
    FileUtils.mkdir_p(parent)
    Dir.mktmpdir('gnav-spec-', parent) do |directory|
      Dir.chdir(directory) { example.run }
    end
  end
end

RSpec.shared_context 'a Git repository' do
  include_context 'a temporary directory'

  before do
    git('init', '--quiet', '--initial-branch=main')
    git('config', 'user.name', 'GNav Specs')
    git('config', 'user.email', 'gnav@example.test')
    git('config', 'commit.gpgsign', 'false')
    git('config', 'tag.gpgsign', 'false')
    commit('Initial commit', 'Initial contents', '2023-01-01T12:00:00Z')
  end

  def git(*arguments, **environment)
    output, error, status = Open3.capture3(environment, 'git', *arguments)
    raise "git #{arguments.join(' ')} failed: #{error}" unless status.success?

    output.strip
  end

  def commit(message, contents, date)
    File.write('notes.txt', contents)
    git('add', 'notes.txt')
    git('commit', '--quiet', '-m', message, 'GIT_AUTHOR_DATE' => date, 'GIT_COMMITTER_DATE' => date)
  end
end
