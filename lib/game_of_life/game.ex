defmodule GameOfLife.Game do
  @default_rows 20
  @default_cols 40

  def rows, do: @default_rows
  def cols, do: @default_cols

  def new(:blinker) do
    %{
      {2, 3} => true,
      {3, 3} => true,
      {4, 3} => true
    }
  end

  def new(:glider) do
    %{
      {1, 2} => true,
      {2, 3} => true,
      {3, 1} => true,
      {3, 2} => true,
      {3, 3} => true
    }
  end

  def new(:pulsar) do
    offsets = [
      {2, 4}, {2, 5}, {2, 6}, {2, 10}, {2, 11}, {2, 12},
      {4, 2}, {4, 7}, {4, 9}, {4, 14},
      {5, 2}, {5, 7}, {5, 9}, {5, 14},
      {6, 2}, {6, 7}, {6, 9}, {6, 14},
      {7, 4}, {7, 5}, {7, 6}, {7, 10}, {7, 11}, {7, 12},
      {9, 4}, {9, 5}, {9, 6}, {9, 10}, {9, 11}, {9, 12},
      {10, 2}, {10, 7}, {10, 9}, {10, 14},
      {11, 2}, {11, 7}, {11, 9}, {11, 14},
      {12, 2}, {12, 7}, {12, 9}, {12, 14},
      {14, 4}, {14, 5}, {14, 6}, {14, 10}, {14, 11}, {14, 12}
    ]
    Map.new(offsets, fn pos -> {pos, true} end)
  end

  def new(:random) do
    for r <- 1..@default_rows,
        c <- 1..@default_cols,
        :rand.uniform() < 0.3,
        into: %{} do
      {{r, c}, true}
    end
  end

  def new do
    new(:glider)
  end

  defp rule(state, 2) do
    state
  end

  defp rule(_state, 3) do
    true
  end

  defp rule(_state, _neighbors) do
    false
  end

  defp get(game, coordinates) do
    Map.get(game, coordinates, false)
  end

  def display(game) do
    1..@default_rows
    |> Enum.map(fn r -> display_row(game, r) end)
    |> Enum.join("\n")
  end

  def display_row(game, row) do
    1..@default_cols
    |> Enum.map(fn c -> get(game, {row, c}) |> cell() end)
    |> Enum.join()
  end

  defp cell(true) do
    "O"
  end

  defp cell(false) do
    "."
  end

  def neighbor_count(board, {row, col}) do
    (for r <- row-1..row+1, c <- col-1..col+1, {r,c} != {row,col}, do:
    Map.get(board, {r,c}, false))
    |> Enum.count(fn x -> x == true end)
  end

  def next_version_of_me_as_a_cell(board, {r, c}) do
    current_state = get(board, {r, c})
    neighbors = neighbor_count(board, {r, c})
    rule(current_state, neighbors)
  end

  def next_board(board) do
    candidates =
      board
      |> Map.keys()
      |> Enum.flat_map(fn {r, c} ->
        for dr <- -1..1, dc <- -1..1, do: {r + dr, c + dc}
      end)
      |> Enum.uniq()

    candidates
    |> Enum.filter(fn pos -> next_version_of_me_as_a_cell(board, pos) end)
    |> Map.new(fn pos -> {pos, true} end)
  end

  def run(pattern \\ :glider, generations \\ 100, delay_ms \\ 150) do
    board = new(pattern)
    loop(board, generations, delay_ms, 0)
  end

  defp loop(_board, max_gen, _delay_ms, gen) when gen >= max_gen, do: :ok

  defp loop(board, max_gen, delay_ms, gen) do
    IO.write(IO.ANSI.clear() <> IO.ANSI.home())
    IO.puts("Conway's Game of Life — Generation #{gen}")
    IO.puts("Pattern: #{map_size(board)} live cells")
    IO.puts(String.duplicate("-", @default_cols))
    IO.puts(display(board))
    IO.puts(String.duplicate("-", @default_cols))
    IO.puts("Press Ctrl+C to quit")
    Process.sleep(delay_ms)
    loop(next_board(board), max_gen, delay_ms, gen + 1)
  end
end
