# frozen_string_literal: true

module Gemma
  # Reads the player's answers and writes messages. The streams and the random
  # number generator are passed in, so tests can script a whole session.
  class Console
    # Raised when the input is closed (Ctrl-D, or the end of a piped file).
    class EndOfInput < StandardError; end

    attr_reader :random

    def initialize(input: $stdin, output: $stdout, random: Random.new)
      @input = input
      @output = output
      @random = random
    end

    def say(text = '')
      @output.puts(text)
    end

    def ask(question)
      @output.print(question)
      @output.flush
      line = @input.gets
      raise EndOfInput if line.nil?

      line.strip
    end

    # Asks again until the answer is a whole number (within range, if given).
    def ask_integer(question, range = nil)
      loop do
        answer = ask(question)
        if answer.match?(/\A[+-]?\d+\z/)
          number = answer.to_i
          return number if range.nil? || range.cover?(number)
        end
        say(range ? "Digite um número entre #{range.min} e #{range.max}." : 'Digite um número inteiro.')
      end
    end

    # Asks again until the answer is S or N. Returns true for S.
    def ask_yes_no(question)
      loop do
        case ask(question).upcase
        when 'S' then return true
        when 'N' then return false
        end
        say 'Responda S ou N.'
      end
    end
  end
end
