# frozen_string_literal: true

module Gemma
  module Games
    # "Higher or Lower": guess the secret number in at most three tries. The
    # player starts with 1000 points and loses half the distance between each
    # wrong guess and the secret number.
    class HigherOrLower < Game
      MAX_ATTEMPTS = 3
      STARTING_POINTS = 1000
      # Largest possible secret number for each difficulty (1 = easy, 5 = hard).
      MAXIMUM_BY_DIFFICULTY = { 1 => 30, 2 => 60, 3 => 100, 4 => 150, 5 => 200 }.freeze

      def self.title
        'Higher or Lower'
      end

      def play
        welcome
        difficulty = ask_integer('Choose a difficulty level (1 easy, 5 hard): ', 1..5)
        loop do
          play_round(difficulty)
          break unless ask_yes_no('Play again? (Y/N) ')
        end
      end

      private

      def welcome
        say 'Welcome to the guessing game'
        name = ask('What is your name? ')
        say "\nLet's start the game, #{name}"
      end

      def play_round(difficulty)
        maximum = MAXIMUM_BY_DIFFICULTY.fetch(difficulty)
        secret = random.rand(maximum) + 1
        say "\nChoosing a secret number between 1 and #{maximum}..."
        say 'Number chosen... try to guess it: what is our number?'

        points = play_attempts(secret)
        say "\nYou have #{points} points.\n"
      end

      # Returns the points left when the round ends, by a right guess or by
      # running out of attempts.
      def play_attempts(secret)
        guesses = []
        MAX_ATTEMPTS.times do |index|
          guesses << ask_guess(index + 1, guesses)
          say_hint(guesses.last, secret)
          break if guesses.last == secret
        end
        STARTING_POINTS - guesses.sum { |guess| (guess - secret).abs / 2.0 }
      end

      def say_hint(guess, secret)
        if guess == secret
          say 'Correct!'
        else
          say(secret > guess ? 'The secret number is higher' : 'The secret number is lower')
        end
      end

      def ask_guess(attempt, guesses)
        say "\nAttempt #{attempt} of #{MAX_ATTEMPTS}"
        say "Guesses so far: #{guesses.empty? ? 'none' : guesses.join(', ')}"
        guess = ask_integer('Enter the number: ')
        say "Did you get it right? You guessed #{guess}"
        guess
      end
    end
  end
end
