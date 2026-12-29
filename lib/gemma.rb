# frozen_string_literal: true

require_relative 'gemma/console'
require_relative 'gemma/game'
require_relative 'gemma/games/higher_or_lower'
require_relative 'gemma/games/tic_tac_toe'
require_relative 'gemma/menu'

module Gemma
  # The games shown in the menu, in order. To add a game: write a class that
  # inherits from Gemma::Game in lib/gemma/games/, require it above and add it here.
  GAMES = [Games::HigherOrLower, Games::TicTacToe].freeze
end
