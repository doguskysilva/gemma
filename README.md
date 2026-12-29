# Gemma

A small collection of classic console games written in Ruby, for learning the language.

## About the name

*Gemma* is Latin for a gem or precious stone, and also the word for a bud on a plant. It is a nod to Ruby and its gems, and to a project that keeps growing.

## Requirements

- Ruby 4.0 (the version is pinned in `.ruby-version`, currently 4.0.6)
- Bundler, only needed for the development tools (RSpec, RuboCop, Rake)

The games themselves use only the Ruby standard library, so `bin/gemma` runs without installing any gems.

## How to run

```sh
bin/gemma
```

The menu lists the games. Type the number of a game to start it. When a game ends you return to the menu. Type `0` to quit.

To install the development tools first:

```sh
bundle install
```

## The games

### Higher or Lower

Guess a secret number in at most three tries.

- You choose a difficulty from 1 to 5. The secret number is drawn from 1 to a maximum that depends on the difficulty: 30, 60, 100, 150 or 200.
- After each guess you are told whether the secret number is higher or lower.
- You start with 1000 points. Each wrong guess takes away half the distance between your guess and the secret number.
- When the round ends you see your points. You can then play again with the same name and difficulty, or go back to the menu.

### Tic-Tac-Toe

Tic-tac-toe for two players on the same keyboard.

- X starts, then the players alternate.
- Each move is a row and a column, both from 0 to 2. The top-left cell is row 0, column 0.
- Three marks in a row, a column or a diagonal win the game.
- If the board fills up with no winner, the game is a draw.
- Choosing a cell that is already taken asks you to pick another one.

## Input

Invalid answers are rejected with a message and the question is asked again. This applies to menu choices, difficulty levels, guesses, board positions and the play-again answer (Y or N, in any case).

Pressing Ctrl-D (end of input) or Ctrl-C at any point ends the program cleanly.

## Layout

```
bin/gemma                            executable that starts the menu
lib/gemma.rb                         loads the code and lists the games (GAMES)
lib/gemma/console.rb                 reads answers and prints messages; holds the random number generator
lib/gemma/game.rb                    base class for every game
lib/gemma/menu.rb                    the main menu
lib/gemma/games/higher_or_lower.rb   Higher or Lower
lib/gemma/games/tic_tac_toe.rb      Tic-Tac-Toe
spec/                                RSpec specs, one file per game and for the menu
```

The console takes its input stream, output stream and random number generator as arguments. The specs use this to script whole sessions with `StringIO` and a fixed random source.

## Tests and lint

```sh
bundle exec rspec      # run the specs
bundle exec rubocop    # run the linter
bundle exec rake       # run both (the default task)
```

The GitHub Actions workflow in `.github/workflows/ci.yml` runs `bundle exec rubocop` and `bundle exec rspec` on pull requests and on pushes to `main`.

## Adding a game

1. Create a class in `lib/gemma/games/` that inherits from `Gemma::Game`. Give it a `self.title` method (the name shown in the menu) and a `play` method that runs one complete game. Use `say`, `ask`, `ask_integer`, `ask_yes_no` and `random` to talk to the player.
2. Require the new file in `lib/gemma.rb`.
3. Add the class to the `GAMES` list in `lib/gemma.rb`. It appears in the menu in that order.
4. Add a spec in `spec/gemma/games/`.
