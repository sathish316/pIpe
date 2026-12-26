# frozen_string_literal: true

# Sends a push notification through Pushover (https://pushover.net).
#
# Options: user (user key), api_tok (application token), message.
class Pipe::Sink::Pushover
  API_URL = "https://api.pushover.net/1/messages.json"

  def initialize(options = {})
    @options = options
  end

  def post
    uri = URI(API_URL)
    response = Net::HTTP.post_form(uri, {
      "token" => @options[:api_tok],
      "user" => @options[:user],
      "message" => @options[:message]
    })
    unless response.is_a?(Net::HTTPSuccess)
      raise Pipe::HTTPError, "Pushover returned #{response.code}: #{response.body}"
    end

    response
  end
end
