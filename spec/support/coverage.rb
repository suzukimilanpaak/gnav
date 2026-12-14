# frozen_string_literal: true

require 'coverage'
require 'fileutils'
require 'json'
require 'open3'

Coverage.start(lines: true, branches: true)

module ProjectCoverage
  ROOT = File.expand_path('../..', __dir__)

  def self.ruby_files
    entries, status = Open3.capture2('git', '-C', ROOT, 'ls-files', '-z', '--cached', '--others', '--exclude-standard')
    raise 'Could not list project Ruby files' unless status.success?

    entries.split("\0").uniq.sort.select do |path|
      absolute_path = File.join(ROOT, path)
      next false if path.start_with?('spec/') || !File.file?(absolute_path)
      next true if path.end_with?('.rb', '.gemspec') || %w[Gemfile Rakefile].include?(File.basename(path))

      File.open(absolute_path, 'rb') { |file| file.gets(256)&.match?(/\A\#!.*\bruby\b/) }
    end
  end

  def self.isolated_targets
    specs = RSpec.configuration.files_to_run
    return [] unless specs.one?

    spec = File.expand_path(specs.first, ROOT)
    return [] unless ARGV.any? { |argument| File.expand_path(argument, ROOT) == spec }

    ENV.fetch('GNAV_COVERAGE_TARGETS', '').split(File::PATH_SEPARATOR)
  end

  def self.dump_summary(summary)
    raw = Coverage.result
    files = ruby_files.to_h do |path|
      absolute_path = File.join(ROOT, path)
      measured = raw[absolute_path]
      lines = measured ? measured.fetch(:lines) : Coverage.line_stub(absolute_path)
      branches = measured&.fetch(:branches)&.values&.reduce({}, :merge)

      [path, { lines: lines, branches: branches&.transform_keys(&:inspect) }]
    end

    targets = isolated_targets
    selected = targets.empty? ? files : targets.to_h { |path| [path, files.fetch(path)] }
    directory = File.expand_path(ENV.fetch('COVERAGE_DIR', 'coverage'), ROOT)
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, 'coverage.json'), JSON.pretty_generate({ ruby: RUBY_VERSION, targets: selected.keys, files: files }))

    lines = selected.values.flat_map { |file| file.fetch(:lines).compact }
    branches = selected.values.flat_map { |file| (file.fetch(:branches) || {}).values }
    unmeasured = selected.keys.select { |path| selected.fetch(path).fetch(:branches).nil? }
    missed_lines = lines.count(0)
    missed_branches = branches.count(0)

    puts "Coverage on Ruby #{RUBY_VERSION} (#{selected.size} files): #{lines.size - missed_lines}/#{lines.size} lines and #{branches.size - missed_branches}/#{branches.size} branches."
    warn "Ruby files without measurements: #{unmeasured.join(', ')}" unless unmeasured.empty?
    abort 'RSpec has pending or skipped examples' unless summary.pending_count.zero?
    abort 'Required line or branch coverage is incomplete' unless missed_lines.zero? && missed_branches.zero? && unmeasured.empty?
  end
end
