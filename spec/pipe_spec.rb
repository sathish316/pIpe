# frozen_string_literal: true

RSpec.describe Pipe::Pipe do
  describe "#execute" do
    let(:input) { Pipe::Input::HackerNews.new }
    let(:filter) { Pipe::Filter::JSONContains.new(attribute: "title", contains: "Clojure") }
    let(:output) { Pipe::Output::Pushover.new(user: "user", api_tok: "token", message: "Found a Clojure post") }

    it "posts to the output if the filter matches" do
      input.expects(:get).returns([{"rank" => 1, "title" => "Clojure is awesome"}])
      output.expects(:post)

      described_class.new(input, filter, output).execute
    end

    it "does not post if the filter does not match" do
      input.expects(:get).returns([{"rank" => 1, "title" => "Haskell is awesome"}])
      output.expects(:post).never

      described_class.new(input, filter, output).execute
    end
  end
end
