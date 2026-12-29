# frozen_string_literal: true

require 'forwardable'

module Gemma
  # Base class for every game listed in the menu.
  #
  # A game is created with a Console and runs one complete game in #play.
  # Subclasses define .title (the name shown in the menu).
  class Game
    extend Forwardable

    def_delegators :@console, :say, :ask, :ask_integer, :ask_yes_no, :random

    def self.title
      raise NotImplementedError, "#{name} must define .title"
    end

    def initialize(console)
      @console = console
    end

    def play
      raise NotImplementedError, "#{self.class.name} must define #play"
    end
  end
end
