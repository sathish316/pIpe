# frozen_string_literal: true

require "webmock/rspec"
require "pipe"

RSpec.configure do |config|
  config.mock_with :mocha
  config.disable_monkey_patching!
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.order = :random
  Kernel.srand config.seed
end

# Tests never reach the network.
WebMock.disable_net_connect!
