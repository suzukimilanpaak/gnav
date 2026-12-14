# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Treeish::Branch do
  include_context 'a Git repository'

  describe '#recents' do
    subject(:branch) { described_class.new }

    before do
      git('checkout', '--quiet', '-b', 'topic')
      commit('Topic commit', 'Topic contents', '2023-01-02T12:00:00Z')
    end

    it 'lists newer branches first and marks the current branch' do
      expect(branch.recents).to eq([
        { name: '* topic', value: 'topic' },
        { name: '  main', value: 'main' }
      ])
    end

    context 'with a detached HEAD' do
      before { git('checkout', '--quiet', '--detach', 'main') }

      it 'lists the named branches without a current branch marker' do
        expect(branch.recents).to eq([
          { name: '  topic', value: 'topic' },
          { name: '  main', value: 'main' }
        ])
      end
    end
  end
end
