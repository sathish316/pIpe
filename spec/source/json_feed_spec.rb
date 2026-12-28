# frozen_string_literal: true

RSpec.describe Pipe::Source::JSONFeed do
  describe "#get" do
    let(:url) { "https://test.example/hackernews.json" }
    let(:posts) do
      [
        {"rank" => "1", "title" => "Haskell is awesome"},
        {"rank" => "2", "title" => "Clojure is awesome"},
        {"rank" => "3", "title" => "Make something people want"}
      ]
    end

    it "gets data from the feed" do
      stub_request(:get, url).to_return(body: posts.to_json)

      expect(described_class.new(url: url).get).to eq(posts)
    end

    it "raises when the feed does not return a success" do
      stub_request(:get, url).to_return(status: 503)

      expect { described_class.new(url: url).get }.to raise_error(Pipe::HTTPError, /503/)
    end
  end
end
