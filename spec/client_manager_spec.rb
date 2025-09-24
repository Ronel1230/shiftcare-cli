require_relative "../lib/client_manager"

RSpec.describe ShiftCare::ClientManager do
  let(:file_path) { File.expand_path("../clients.json", __dir__) }
  let(:manager) { described_class.new(file_path) }

  describe "#search_by_name" do
    it "finds clients whose names partially match the query" do
      results = manager.search_by_name("john")
      expect(results).to all(include("full_name"))
    end

    it "is case-insensitive when searching" do
      results_lower = manager.search_by_name("john")
      results_upper = manager.search_by_name("JOHN")
      expect(results_lower).to eq(results_upper)
    end

    it "returns empty array if no client matches" do
      results = manager.search_by_name("zzzxxx")
      expect(results).to eq([])
    end

    it "ignores clients with missing names" do
      # simulate a bad dataset
      bad_manager = ShiftCare::ClientManager.new(file_path)
      allow(bad_manager).to receive(:clients).and_return([{ "id" => 1 }])
      results = bad_manager.search_by_name("john")
      expect(results).to eq([])
    end
  end

  describe "#find_duplicates" do
    it "returns a hash of duplicate emails" do
      duplicates = manager.find_duplicates
      expect(duplicates).to be_a(Hash)
    end

    it "returns empty hash if no duplicates exist" do
      clean_data = [
        { "id" => 1, "full_name" => "A", "email" => "a@test.com" },
        { "id" => 2, "full_name" => "B", "email" => "b@test.com" }
      ]
      clean_manager = ShiftCare::ClientManager.new(file_path)
      allow(clean_manager).to receive(:clients).and_return(clean_data)

      duplicates = clean_manager.find_duplicates
      expect(duplicates).to eq({})
    end

    it "groups multiple clients under the same duplicate email" do
      dup_data = [
        { "id" => 1, "full_name" => "A", "email" => "dup@test.com" },
        { "id" => 2, "full_name" => "B", "email" => "dup@test.com" },
        { "id" => 3, "full_name" => "C", "email" => "other@test.com" }
      ]
      dup_manager = ShiftCare::ClientManager.new(file_path)
      allow(dup_manager).to receive(:clients).and_return(dup_data)

      duplicates = dup_manager.find_duplicates
      expect(duplicates.keys).to include("dup@test.com")
      expect(duplicates["dup@test.com"].size).to eq(2)
    end

    it "handles clients with missing emails gracefully" do
      bad_data = [
        { "id" => 1, "full_name" => "No Email" }
      ]
      bad_manager = ShiftCare::ClientManager.new(file_path)
      allow(bad_manager).to receive(:clients).and_return(bad_data)

      duplicates = bad_manager.find_duplicates
      expect(duplicates).to eq({})
    end
  end
end