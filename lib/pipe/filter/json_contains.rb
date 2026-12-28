# frozen_string_literal: true

# Matches an item whose attribute matches a pattern. `contains` is a regular
# expression, so "Ask HN" matches "Ask HN: ..." and "^Show HN" matches only
# titles that start with it.
class Pipe::Filter::JSONContains
  def initialize(options)
    @attribute = options.fetch(:attribute).to_s
    @pattern = Regexp.new(options.fetch(:contains).to_s)
  end

  def match?(object)
    @pattern.match?(object[@attribute].to_s)
  end
end
