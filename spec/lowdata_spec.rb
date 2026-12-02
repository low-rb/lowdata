# frozen_string_literal: true

require_relative '../lib/lowdata'
require_relative 'helpers/database'

RSpec.describe LowData do
  describe '.table' do
    it 'names the table after the repository' do
      stub_const('BlogPostsData', Class.new(described_class))
      expect(BlogPostsData.table).to eq(:blog_posts)
    end
  end

  describe '.const_missing' do
    it 'resolves constants in a repository to snake case tables' do
      repository = Class.new(described_class)
      expect(repository.const_missing(:BlogPosts).table).to eq(:blog_posts)
    end

    it 'raises for Table when the repository has no table' do
      expect { Class.new(described_class).const_missing(:Table) }.to raise_error(LowData::ConfigError)
    end

    it 'does not resolve constants on LowData itself' do
      expect { LowData::Typo }.to raise_error(NameError)
    end
  end

  describe '.transaction' do
    let(:database) { SpecDatabase.connect }

    before do
      database.create_table(:users) { primary_key :id }
      database.create_table(:posts) do
        primary_key :id
        String :title
      end
      described_class.database = database
    end

    after { described_class.database = nil }

    it 'keeps every write in the block when it finishes' do
      described_class.transaction do
        database[:users].insert
        database[:posts].insert(title: 'Rye')
      end

      expect([database[:users].count, database[:posts].count]).to eq([1, 1])
    end

    it 'undoes every write in the block when it raises' do
      expect do
        described_class.transaction do
          database[:users].insert
          raise 'Failed'
        end
      end.to raise_error('Failed')

      expect(database[:users].count).to eq(0)
    end

    it 'takes Sequel\'s options' do
      described_class.transaction(rollback: :always) { database[:users].insert }

      expect(database[:users].count).to eq(0)
    end

    it 'raises without a database' do
      described_class.database = nil

      expect { described_class.transaction { nil } }.to raise_error(LowData::ConfigError)
    end
  end
end
