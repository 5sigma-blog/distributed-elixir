defmodule ElixirCluster.Worker do
  use GenServer
  require Logger

  def start_link(_) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def compute(numbers) do
    nodes =
      Node.list()
      |> Enum.shuffle()

    node_count = length(nodes)
    number_count = length(numbers)
    chunk_size = div(number_count + node_count - 1, node_count)

    chunks = Enum.chunk_every(numbers, chunk_size)

    Enum.zip(nodes, chunks)
    |> Enum.map(fn {node, numbers} ->
      GenServer.call({__MODULE__, node}, {:compute, numbers})
    end)
    |> Enum.reduce([], fn {:ok, _node, factors}, acc -> acc ++ factors end)
  end

  @impl GenServer
  def init(state), do: {:ok, state}

  @impl GenServer
  def handle_call({:compute, numbers}, _from, state) do
    Logger.info("Receiving work request from for #{length(numbers)} number(s)")
    results = Enum.map(numbers, &{&1, factor(&1, 2, [])})
    {:reply, {:ok, node(), results}, state}
  end

  defp factor(1, _factor, acc), do: acc

  defp factor(number, factor, acc) when factor * factor > number do
    acc ++ [number]
  end

  defp factor(number, factor, acc) do
    if rem(number, factor) == 0 do
      factor(div(number, factor), factor, acc ++ [factor])
    else
      factor(number, factor + 1, acc)
    end
  end
end
