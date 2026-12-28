# frozen_string_literal: true

RSpec.describe Pipe::Output::Pushover do
  around do |example|
    saved = ENV.to_h.slice("PIPE_PUSHOVER_USER", "PIPE_PUSHOVER_API")
    ENV["PIPE_PUSHOVER_USER"] = "env-user"
    ENV["PIPE_PUSHOVER_API"] = "env-token"
    example.run
  ensure
    %w[PIPE_PUSHOVER_USER PIPE_PUSHOVER_API].each { |key| ENV.delete(key) }
    ENV.update(saved)
  end

  it "reads its keys from the environment" do
    stub = stub_request(:post, "https://api.pushover.net/1/messages.json")
      .with(body: {"token" => "env-token", "user" => "env-user", "message" => "hi"})

    described_class.new(message: "hi").post

    expect(stub).to have_been_requested
  end

  it "lets options override the environment" do
    stub = stub_request(:post, "https://api.pushover.net/1/messages.json")
      .with(body: {"token" => "my-token", "user" => "env-user", "message" => "hi"})

    described_class.new(api_tok: "my-token", message: "hi").post

    expect(stub).to have_been_requested
  end
end
