# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Treeish::Tag do
  include_context 'a Git repository'

  describe '#recents' do
    subject(:tag) { described_class.new }

    it 'returns an empty list for a repository without tags' do
      expect(tag.recents).to eq([])
    end

    context 'with tags on separate commits' do
      before do
        git('tag', 'v1.0.0')
        commit('Second release', 'Second release contents', '2023-01-02T12:00:00Z')
        git('tag', 'v2.0.0')
      end

      it 'lists newer tags first and marks the tag on the current commit' do
        expect(tag.recents).to eq([
          { name: '* v2.0.0', value: 'v2.0.0' },
          { name: '  v1.0.0', value: 'v1.0.0' }
        ])
      end

      context 'when the current commit has no tag' do
        before { commit('Unreleased changes', 'Unreleased contents', '2023-01-03T12:00:00Z') }

        it 'lists the tags without a current tag marker' do
          expect(tag.recents).to eq([
            { name: '  v2.0.0', value: 'v2.0.0' },
            { name: '  v1.0.0', value: 'v1.0.0' }
          ])
        end
      end
    end
  end
end
