# frozen_string_literal: true

require 'psych'

RSpec.describe 'The RSpec workflow Ruby matrix' do
  let(:workflow_path) { File.expand_path('../.github/workflows/rspec.yml', __dir__) }
  let(:workflow) { Psych.safe_load(File.read(workflow_path)) }
  let(:ruby_versions) { workflow.fetch('jobs').fetch('spec').fetch('strategy').fetch('matrix').fetch('ruby-version') }

  it 'schedules Ruby 4.0 alongside the existing Ruby versions' do
    expect(ruby_versions).to eq(%w[4.0 3.4 3.3 3.2 3.1 3.0 2.7])
  end
end
