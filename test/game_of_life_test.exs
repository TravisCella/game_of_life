defmodule GameOfLifeTest do
  use ExUnit.Case

  alias GameOfLife.Game

  test "blinker oscillates" do
    board = Game.new(:blinker)
    next = Game.next_board(board)
    assert Map.get(next, {3, 2}, false) == true
    assert Map.get(next, {3, 3}, false) == true
    assert Map.get(next, {3, 4}, false) == true
    assert Map.get(next, {2, 3}, false) == false
    assert Map.get(next, {4, 3}, false) == false
  end

  test "blinker returns to original after two generations" do
    board = Game.new(:blinker)
    after_two = board |> Game.next_board() |> Game.next_board()
    assert after_two == board
  end

  test "neighbor_count returns correct count for center of blinker" do
    board = Game.new(:blinker)
    assert Game.neighbor_count(board, {3, 3}) == 2
    assert Game.neighbor_count(board, {3, 2}) == 3
  end

  test "next_version_of_me_as_a_cell applies rules correctly" do
    board = Game.new(:blinker)
    assert Game.next_version_of_me_as_a_cell(board, {3, 3}) == true
    assert Game.next_version_of_me_as_a_cell(board, {3, 2}) == true
    assert Game.next_version_of_me_as_a_cell(board, {1, 1}) == false
  end

  test "empty board stays empty" do
    board = %{}
    assert Game.next_board(board) == %{}
  end

  test "glider moves diagonally" do
    board = Game.new(:glider)
    gen4 = board |> Game.next_board() |> Game.next_board() |> Game.next_board() |> Game.next_board()
    assert map_size(gen4) == 5
  end

  test "display renders board as string" do
    board = Game.new(:blinker)
    output = Game.display(board)
    assert is_binary(output)
    assert String.contains?(output, "O")
    assert String.contains?(output, ".")
  end
end
