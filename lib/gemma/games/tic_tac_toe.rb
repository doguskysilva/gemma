# frozen_string_literal: true

module Gemma
  module Games
    # "Jogo da Velha": X and O take turns marking a 3x3 board. The first player
    # to fill a whole line wins; a full board with no line is a draw.
    #
    # Positions are row and column numbers from 0 to 2.
    class TicTacToe < Game
      EMPTY = ' '
      SEPARATOR = '   ---+---+---'

      # Every way to win, as lists of [row, column] cells.
      LINES = [
        [[0, 0], [0, 1], [0, 2]],
        [[1, 0], [1, 1], [1, 2]],
        [[2, 0], [2, 1], [2, 2]],
        [[0, 0], [1, 0], [2, 0]],
        [[0, 1], [1, 1], [2, 1]],
        [[0, 2], [1, 2], [2, 2]],
        [[0, 0], [1, 1], [2, 2]],
        [[0, 2], [1, 1], [2, 0]]
      ].freeze

      def self.title
        'Jogo da Velha'
      end

      # True when +mark+ fills one of the LINES on +board+.
      def self.winner?(board, mark)
        LINES.any? { |line| line.all? { |row, column| board[row][column] == mark } }
      end

      def play
        say 'Jogo da Velha. X começa.'
        say 'Informe a linha e a coluna de 0 a 2 em cada jogada.'
        board = Array.new(3) { Array.new(3, EMPTY) }
        mark = play_turns(board)
        show_board(board)
        announce_result(board, mark)
      end

      private

      # Players take turns until a move ends the game. Returns the last mark played.
      def play_turns(board)
        mark = 'X'
        loop do
          show_board(board)
          say "Vez do jogador #{mark}"
          row, column = ask_empty_cell(board)
          board[row][column] = mark
          return mark if finished?(board, mark)

          mark = mark == 'X' ? 'O' : 'X'
        end
      end

      def announce_result(board, mark)
        if self.class.winner?(board, mark)
          say "Jogador #{mark} venceu!"
        else
          say 'Empate! Ninguém venceu.'
        end
      end

      # The game ends when the last mark won or the board is full.
      def finished?(board, mark)
        self.class.winner?(board, mark) || board.flatten.none?(EMPTY)
      end

      def show_board(board)
        say '    0   1   2'
        board.each_with_index do |cells, row|
          say "#{row}  #{cells.map { |cell| " #{cell} " }.join('|')}"
          say SEPARATOR if row < 2
        end
      end

      # Asks for a row and column until the player picks an empty cell.
      def ask_empty_cell(board)
        loop do
          row = ask_integer('Linha (0 a 2): ', 0..2)
          column = ask_integer('Coluna (0 a 2): ', 0..2)
          return [row, column] if board[row][column] == EMPTY

          say 'Essa casa já está ocupada. Escolha uma casa vazia.'
        end
      end
    end
  end
end
