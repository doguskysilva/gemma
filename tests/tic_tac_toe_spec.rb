# frozen_string_literal: true

require 'rspec'
require_relative '../core_tic_tac_toe.rb'

describe '#' do
  it 'should be false with all zeros values' do
    board = [[0, 0, 0],[0, 0, 0],[0, 0, 0]]
    expect(check_win(board)).to eq(false)
  end
end
