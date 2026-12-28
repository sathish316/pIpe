# frozen_string_literal: true

RSpec.describe Pipe::Input::HackerNews do
  describe "#get" do
    let(:api) { "https://hacker-news.firebaseio.com/v0" }

    def stub_item(id, title)
      stub_request(:get, "#{api}/item/#{id}.json").to_return(body: {
        "by" => "pg", "id" => id, "score" => 100, "time" => 1_175_714_200,
        "title" => title, "type" => "story", "url" => "https://example.com/#{id}"
      }.to_json)
    end

    before do
      stub_request(:get, "#{api}/topstories.json").to_return(body: [11, 22, 33].to_json)
      stub_item(11, "Haskell is awesome")
      stub_item(22, "Clojure is awesome")
      stub_item(33, "Make something people want")
    end

    it "gets the top stories in rank order" do
      stories = described_class.new.get

      expect(stories.map { |s| s["title"] }).to eq(["Haskell is awesome", "Clojure is awesome", "Make something people want"])
      expect(stories.first).to eq(
        "rank" => 1, "id" => 11, "title" => "Haskell is awesome",
        "url" => "https://example.com/11", "score" => 100, "by" => "pg"
      )
    end

    it "fetches only up to the limit" do
      stories = described_class.new(limit: 2).get

      expect(stories.size).to eq(2)
      expect(a_request(:get, "#{api}/item/33.json")).not_to have_been_made
    end

    it "skips items the API returns as null" do
      stub_request(:get, "#{api}/item/22.json").to_return(body: "null")

      expect(described_class.new.get.map { |s| s["rank"] }).to eq([1, 3])
    end
  end
end
