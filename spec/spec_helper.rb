# frozen_string_literal: true

require 'stringio'
require_relative '../lib/gemma'

module GameHelpers
  # Plays +game_class+ with the given answers (one per line) and returns
  # everything the game printed. Raises whatever the game raises.
  def play_with(game_class, *answers, random: Random.new(1))
    output = StringIO.new
    input = StringIO.new(answers.map { |answer| "#{answer}\n" }.join)
    console = Gemma::Console.new(input:, output:, random:)
    game_class.new(console).play
    output.string
  end
end

RSpec.configure do |config|
  config.include GameHelpers
  config.disable_monkey_patching!
  config.expect_with :rspec do |expectations|
    expectations.syntax = :expect
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.order = :random
  Kernel.srand config.seed
end
