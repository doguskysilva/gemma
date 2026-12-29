# frozen_string_literal: true

RSpec.describe Gemma::Games::TicTacToe do
  def empty_board
    Array.new(3) { Array.new(3, ' ') }
  end

  describe '.winner?' do
    described_class::LINES.each do |line|
      it "detects a win on the line #{line.inspect}" do
        board = empty_board
        line.each { |row, column| board[row][column] = 'X' }

        expect(described_class.winner?(board, 'X')).to be(true)
        expect(described_class.winner?(board, 'O')).to be(false)
      end
    end

    it 'is not a win when the line is mixed' do
      board = empty_board
      board[0] = %w[X O X]

      expect(described_class.winner?(board, 'X')).to be(false)
    end

    it 'is not a win with only two marks in a line' do
      board = empty_board
      board[1][0] = 'O'
      board[1][1] = 'O'

      expect(described_class.winner?(board, 'O')).to be(false)
    end

    it 'has all eight lines' do
      expect(described_class::LINES.size).to eq(8)
    end
  end

  # Moves are given as row and column answers in order: "0", "0" is row 0, column 0.
  it 'lets X win on the top row' do
    # X: (0,0) (0,1) (0,2); O: (1,0) (1,1)
    output = play_with(described_class, '0', '0', '1', '0', '0', '1', '1', '1', '0', '2')

    expect(output).to include('Player X wins!')
    expect(output).not_to include('Draw')
  end

  it 'lets O win on the right column' do
    # X: (0,0) (0,1) (1,0); O: (0,2) (1,2) (2,2)
    output = play_with(described_class, '0', '0', '0', '2', '0', '1', '1', '2', '1', '0', '2', '2')

    expect(output).to include('Player O wins!')
  end

  it 'ends in a draw when the board fills with no line' do
    # X O X / X O O / O X X
    moves = %w[0 0 0 1 0 2 1 1 1 0 1 2 2 1 2 0 2 2]
    output = play_with(described_class, *moves)

    expect(output).to include('Draw! Nobody won.')
    expect(output).not_to include('wins!')
  end

  it 'asks for a row and column that are both between 0 and 2' do
    # X: row 3 (bad), row 0, column -1 (bad), column 0 -> (0,0)
    # O: row x (bad), row 1, column 1 -> (1,1)
    # X: (0,1), O: (2,2), X: (0,2) completes the top row
    output = play_with(described_class, '3', '0', '-1', '0', 'x', '1', '1', '1', '0', '1', '2', '2', '0', '2')

    expect(output.scan('Enter a number between 0 and 2.').size).to eq(3)
    expect(output).to include('Player X wins!')
  end

  it 'asks again when a row or column is not a whole number' do
    # X: (0,0) after a bad row; O: (1,1); X: (0,1); O: (2,2); X: (0,2) wins
    output = play_with(described_class, '1.5', '0', '0', '1', '1', '0', '1', '2', '2', '0', '2')

    expect(output).to include('Enter a number between 0 and 2.')
    expect(output).to include('Player X wins!')
  end

  it 'asks again when the cell is already taken' do
    # X: (0,0); O tries (0,0) again, then picks (0,1); X: (1,1); O: (1,0); X: (2,2) wins the diagonal
    output = play_with(described_class, '0', '0', '0', '0', '0', '1', '1', '1', '1', '0', '2', '2')

    expect(output).to include('That cell is already taken. Choose an empty cell.')
    expect(output).to include('Player X wins!')
  end

  it 'shows the board and says whose turn it is, starting with X' do
    output = play_with(described_class, '0', '0', '1', '1', '0', '1', '1', '0', '0', '2')

    expect(output).to include('Turn of player X', 'Turn of player O')
    expect(output).to include('    0   1   2')
    expect(output).to include('0   X |   |   ')
  end

  it 'raises EndOfInput when the input ends in the middle of the game' do
    expect { play_with(described_class, '0', '0') }.to raise_error(Gemma::Console::EndOfInput)
  end

  it 'has a title for the menu' do
    expect(described_class.title).to eq('Tic-Tac-Toe')
  end
end
