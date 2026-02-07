defmodule Mix.Tasks.Play do
  @moduledoc "Run Conway's Game of Life in the terminal"
  @shortdoc "Run Game of Life"

  use Mix.Task

  @impl Mix.Task
  def run(args) do
    pattern =
      case args do
        ["blinker"] -> :blinker
        ["glider"] -> :glider
        ["pulsar"] -> :pulsar
        ["random"] -> :random
        _ -> :glider
      end

    IO.puts("Starting Game of Life with pattern: #{pattern}")
    IO.puts("Press Ctrl+C to quit\n")
    Process.sleep(1000)
    GameOfLife.Game.run(pattern, 500, 150)
  end
end
