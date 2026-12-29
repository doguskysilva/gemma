# frozen_string_literal: true

RSpec.describe Gemma::Games::HigherOrLower do
  # Random double that makes the secret number (rand + 1) equal to +secret+.
  def random_with_secret(secret, maximum = 30)
    instance_double(Random, rand: secret - 1).tap do |random|
      allow(random).to receive(:rand).with(maximum).and_return(secret - 1)
    end
  end

  describe 'difficulty' do
    {
      1 => 30, 2 => 60, 3 => 100, 4 => 150, 5 => 200
    }.each do |difficulty, maximum|
      it "draws the secret number from 1 to #{maximum} on difficulty #{difficulty}" do
        random = instance_double(Random)
        allow(random).to receive(:rand).and_return(0)

        output = play_with(described_class, 'Ana', difficulty, '1', 'N', random:)

        expect(random).to have_received(:rand).with(maximum)
        expect(output).to include("between 1 and #{maximum}")
      end
    end

    it 're-prompts for a difficulty outside 1 to 5 or not a number' do
      output = play_with(described_class, 'Ana', '0', '6', 'abc', '1', '10', 'N', random: random_with_secret(10))

      expect(output.scan('Enter a number between 1 and 5.').size).to eq(3)
      expect(output).to include('You have 1000.0 points.')
    end
  end

  describe 'winning and losing' do
    it 'wins on the first guess with 1000 points' do
      output = play_with(described_class, 'Ana', '1', '10', 'N', random: random_with_secret(10))

      expect(output).to include('Correct!', 'You have 1000.0 points.')
      expect(output).to include('Attempt 1 of 3')
      expect(output).not_to include('Attempt 2')
    end

    it 'tells the player whether the secret number is higher or lower' do
      output = play_with(described_class, 'Ana', '1', '5', '20', '10', 'N', random: random_with_secret(10))

      expect(output).to include('The secret number is higher', 'The secret number is lower', 'Correct!')
    end

    it 'loses half the distance to the secret number from the score on each wrong guess' do
      # Secret 10: guesses 4 (-3.0) and 8 (-1.0) then 10 is right.
      output = play_with(described_class, 'Ana', '1', '4', '8', '10', 'N', random: random_with_secret(10))

      expect(output).to include('You have 996.0 points.')
    end

    it 'ends the round after three wrong guesses without a win' do
      # Secret 10: guesses 1 (-4.5), 2 (-4.0), 3 (-3.5) total 12.
      output = play_with(described_class, 'Ana', '1', '1', '2', '3', 'N', random: random_with_secret(10))

      expect(output).not_to include('Correct!')
      expect(output).to include('Attempt 3 of 3', 'You have 988.0 points.')
    end

    it 'does not count a non-number guess as an attempt' do
      output = play_with(described_class, 'Ana', '1', 'abc', '10', 'N', random: random_with_secret(10))

      expect(output).to include('Enter a whole number.', 'You have 1000.0 points.')
      expect(output).not_to include('Attempt 2')
    end
  end

  describe 'play again' do
    it 'plays another round with the same name and difficulty when the answer is Y' do
      random = instance_double(Random)
      allow(random).to receive(:rand).with(30).and_return(9, 4)

      output = play_with(described_class, 'Ana', '1', '10', 'Y', '5', 'N', random:)

      expect(output.scan('Choosing a secret number').size).to eq(2)
      expect(output.scan("Let's start the game, Ana").size).to eq(1)
      expect(output).to include('You have 1000.0 points.')
    end

    it 'stops when the answer is N' do
      output = play_with(described_class, 'Ana', '1', '10', 'N', random: random_with_secret(10))

      expect(output.scan('Choosing a secret number').size).to eq(1)
    end

    it 'asks again when the answer is neither Y nor N' do
      output = play_with(described_class, 'Ana', '1', '10', 'maybe', 'n', random: random_with_secret(10))

      expect(output).to include('Answer Y or N.')
      expect(output.scan('Choosing a secret number').size).to eq(1)
    end
  end

  it 'raises EndOfInput when the input ends in the middle of a round' do
    expect { play_with(described_class, 'Ana', '1') }.to raise_error(Gemma::Console::EndOfInput)
  end

  it 'has a title for the menu' do
    expect(described_class.title).to eq('Higher or Lower')
  end
end
