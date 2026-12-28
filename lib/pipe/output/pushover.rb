# frozen_string_literal: true

# Pushover with its keys read from PIPE_PUSHOVER_USER and PIPE_PUSHOVER_API.
# Keys passed as options win over the environment.
class Pipe::Output::Pushover < Pipe::Sink::Pushover
  def initialize(options = {})
    super({user: ENV["PIPE_PUSHOVER_USER"], api_tok: ENV["PIPE_PUSHOVER_API"]}.merge(options))
  end
end
