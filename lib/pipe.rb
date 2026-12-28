# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

require_relative "pipe/version"

# pIpe links a source of data to a sink through a filter, like a Unix pipe:
#
#   hacker_news = Pipe::Input::HackerNews.new
#   apple_post = Pipe::Filter::JSONContains.new(attribute: "title", contains: "Apple")
#   pushover = Pipe::Output::Pushover.new(message: "Found an Apple post on Hacker News")
#   Pipe::Pipe.new(hacker_news, apple_post, pushover).execute
module Pipe
  class Error < StandardError; end

  # Raised when a source or sink gets an HTTP response that isn't a success.
  class HTTPError < Error; end

  # Where data comes from: anything with a #get that returns an array of items.
  module Source; end

  # Ready-made sources for particular sites.
  module Input; end

  # Where notifications go: anything with a #post.
  module Sink; end

  # Ready-made sinks configured from the environment.
  module Output; end

  # Decides whether an item matters: anything with a #match?(item).
  module Filter; end
end

%w[source input sink output filter].each do |dir|
  Dir[File.join(__dir__, "pipe", dir, "*.rb")].sort.each { |path| require path }
end

module Pipe
  # Runs the input, and posts to the output if any item matches the filter.
  class Pipe
    def initialize(input, filter, output)
      @input = input
      @filter = filter
      @output = output
    end

    def execute
      data = @input.get
      notify = data.any? { |datum| @filter.match?(datum) }
      @output.post if notify
    end
  end
end
