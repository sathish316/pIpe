# frozen_string_literal: true

RSpec.describe Pipe::Filter::JSONContains do
  describe "#match?" do
    let(:filter) { described_class.new(attribute: "title", contains: "Clojure") }

    it "matches an object whose attribute contains the text" do
      expect(filter.match?({"rank" => "1", "title" => "Clojure is awesome"})).to be(true)
    end

    it "does not match an object whose attribute lacks the text" do
      expect(filter.match?({"rank" => "1", "title" => "Haskell is awesome"})).to be(false)
    end

    it "does not match an object without the attribute" do
      expect(filter.match?({"rank" => "1"})).to be(false)
    end

    it "treats contains as a regular expression" do
      show_hn = described_class.new(attribute: "title", contains: "^Show HN")

      expect(show_hn.match?({"title" => "Show HN: pIpe"})).to be(true)
      expect(show_hn.match?({"title" => "Not a Show HN"})).to be(false)
    end
  end
end
