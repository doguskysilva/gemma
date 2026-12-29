# frozen_string_literal: true

module Gemma
  module Games
    # "Maior ou Menor": guess the secret number in at most three tries. The
    # player starts with 1000 points and loses half the distance between each
    # wrong guess and the secret number.
    class MaiorMenor < Game
      MAX_ATTEMPTS = 3
      STARTING_POINTS = 1000
      # Largest possible secret number for each difficulty (1 = easy, 5 = hard).
      MAXIMUM_BY_DIFFICULTY = { 1 => 30, 2 => 60, 3 => 100, 4 => 150, 5 => 200 }.freeze

      def self.title
        'Maior ou Menor'
      end

      def play
        welcome
        difficulty = ask_integer('Qual o nível de dificuldade que deseja (1 fácil, 5 difícil): ', 1..5)
        loop do
          play_round(difficulty)
          break unless ask_yes_no('Deseja jogar novamente? (S/N) ')
        end
      end

      private

      def welcome
        say 'Bem-vindo ao jogo de adivinhação'
        name = ask('Qual é o seu nome? ')
        say "\nVamos iniciar o jogo, #{name}"
      end

      def play_round(difficulty)
        maximum = MAXIMUM_BY_DIFFICULTY.fetch(difficulty)
        secret = random.rand(maximum) + 1
        say "\nEscolhendo um número secreto entre 1 e #{maximum}..."
        say 'Número escolhido... tente adivinhar: qual é o nosso número?'

        points = play_attempts(secret)
        say "\nVocê ficou com #{points} pontos.\n"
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
          say 'Acertou!'
        else
          say(secret > guess ? 'O número secreto é maior' : 'O número secreto é menor')
        end
      end

      def ask_guess(attempt, guesses)
        say "\nTentativa Nº #{attempt} de #{MAX_ATTEMPTS}"
        say "Chutes até o momento: #{guesses.empty? ? 'nenhum' : guesses.join(', ')}"
        guess = ask_integer('Entre com o número: ')
        say "Será que você acertou? Você chutou #{guess}"
        guess
      end
    end
  end
end
