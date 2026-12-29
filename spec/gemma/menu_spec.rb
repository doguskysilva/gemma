# frozen_string_literal: true

RSpec.describe Gemma::Menu do
  subject(:run_menu) { menu.run }

  let(:output) { StringIO.new }
  let(:menu) { described_class.new(console, games: games) }
  let(:console) { Gemma::Console.new(input: StringIO.new(answers.map { |a| "#{a}\n" }.join), output:) }
  let(:answers) { [] }
  let(:games) { [recording_game] }

  # A stand-in game that prints a message when it is played.
  let(:recording_game) do
    Class.new(Gemma::Game) do
      def self.title
        'Fake game'
      end

      def play
        say 'playing'
      end
    end
  end

  it 'lists the games and the option to quit' do
    answers.replace(['0'])
    run_menu

    expect(output.string).to include('1 - Fake game', '0 - Quit')
  end

  it 'starts the chosen game and returns to the menu when it ends' do
    answers.replace(%w[1 1 0])
    run_menu

    expect(output.string.scan('playing').size).to eq(2)
    expect(output.string).to include('See you later!')
  end

  it 'quits when 0 is chosen without starting any game' do
    answers.replace(['0'])
    run_menu

    expect(output.string).not_to include('playing')
  end

  it 're-prompts on invalid input' do
    answers.replace(%w[abc 9 0])
    run_menu

    expect(output.string).to include('Enter a number between 0 and 1.')
    expect(output.string).to include('See you later!')
  end

  it 'exits cleanly at end of input (Ctrl-D)' do
    answers.replace([])
    expect { run_menu }.not_to raise_error
    expect(output.string).to end_with("See you later!\n")
  end

  it 'exits cleanly on Ctrl-C while a game is running' do
    interrupted_game = Class.new(Gemma::Game) do
      def self.title = 'Interrupted'
      def play = raise(Interrupt)
    end
    menu = described_class.new(console, games: [interrupted_game])
    answers.replace(['1'])

    expect { menu.run }.not_to raise_error
    expect(output.string).to end_with("See you later!\n")
  end

  it 'offers the real games in the registry' do
    answers.replace(['0'])
    described_class.new(console).run

    expect(output.string).to include('1 - Higher or Lower', '2 - Tic-Tac-Toe')
  end

  it 'starts tic-tac-toe when it is chosen from the real registry' do
    answers.replace(%w[2])
    described_class.new(console).run

    expect(output.string).to include('Turn of player X')
  end
end
