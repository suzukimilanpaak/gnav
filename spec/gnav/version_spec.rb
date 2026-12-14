# frozen_string_literal: true

require_relative '../spec_helper'

describe GNav do
  it 'returns the release version as a major, minor and patch string' do
    expect(GNav.version).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
