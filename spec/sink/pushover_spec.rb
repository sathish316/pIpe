# frozen_string_literal: true

RSpec.describe Pipe::Sink::Pushover do
  describe "#post" do
    let(:api) { "https://api.pushover.net/1/messages.json" }
    let(:sink) { described_class.new(user: "user-key", api_tok: "app-token", message: "Found it") }

    it "sends the message to Pushover" do
      stub = stub_request(:post, api)
        .with(body: {"token" => "app-token", "user" => "user-key", "message" => "Found it"})
        .to_return(body: '{"status":1}')

      sink.post

      expect(stub).to have_been_requested
    end

    it "raises when Pushover refuses the message" do
      stub_request(:post, api).to_return(status: 400, body: '{"status":0}')

      expect { sink.post }.to raise_error(Pipe::HTTPError, /400/)
    end
  end
end
