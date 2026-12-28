# frozen_string_literal: true

# The Hacker News front page, from the official Hacker News API
# (https://github.com/HackerNews/API). Each item is a hash with "rank",
# "id", "title", "url", "score" and "by".
#
# Options:
#   limit: how many top stories to fetch (default 30, one front page)
#   url:   base URL of the API, for testing against another server
class Pipe::Input::HackerNews < Pipe::Source::JSONFeed
  API_URL = "https://hacker-news.firebaseio.com/v0"
  DEFAULT_LIMIT = 30

  def initialize(options = {})
    super({url: API_URL, limit: DEFAULT_LIMIT}.merge(options))
  end

  def get
    base = @options[:url].chomp("/")
    ids = fetch_json(URI("#{base}/topstories.json")).first(@options[:limit])
    ids.each_with_index.filter_map do |id, index|
      item = fetch_json(URI("#{base}/item/#{id}.json"))
      next unless item

      {
        "rank" => index + 1,
        "id" => item["id"],
        "title" => item["title"],
        "url" => item["url"],
        "score" => item["score"],
        "by" => item["by"]
      }
    end
  end
end
