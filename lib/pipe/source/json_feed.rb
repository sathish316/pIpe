# frozen_string_literal: true

# Any JSON feed: #get fetches the URL and returns the parsed JSON.
class Pipe::Source::JSONFeed
  def initialize(options = {})
    @options = options
  end

  def get
    fetch_json(URI(@options.fetch(:url)))
  end

  private

  def fetch_json(uri)
    response = Net::HTTP.get_response(uri)
    unless response.is_a?(Net::HTTPSuccess)
      raise Pipe::HTTPError, "GET #{uri} returned #{response.code}"
    end

    JSON.parse(response.body)
  end
end
