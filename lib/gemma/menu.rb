# frozen_string_literal: true

module Gemma
  # The main screen. Lists the games, starts the one the player picks and comes
  # back here when it ends. Choosing 0 quits.
  class Menu
    QUIT = 0

    def initialize(console, games: GAMES)
      @console = console
      @games = games
    end

    def run
      @console.say 'Bem-vindo ao Gemma!'
      play_until_quit
      goodbye
    rescue Console::EndOfInput, Interrupt
      # Ctrl-D or Ctrl-C: leave quietly instead of showing an error.
      @console.say
      goodbye
    end

    private

    def play_until_quit
      loop do
        show_options
        choice = @console.ask_integer('Escolha uma opção: ', QUIT..@games.size)
        break if choice == QUIT

        @games[choice - 1].new(@console).play
      end
    end

    def show_options
      @console.say
      @console.say 'Jogos disponíveis:'
      @games.each_with_index do |game, index|
        @console.say "  #{index + 1} - #{game.title}"
      end
      @console.say "  #{QUIT} - Sair"
    end

    def goodbye
      @console.say 'Até logo!'
    end
  end
end
