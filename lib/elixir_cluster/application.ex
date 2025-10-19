defmodule ElixirCluster.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Cluster.Supervisor, [topologies(), [name: ElixirCluster.ClusterSupervisor]]},
      ElixirCluster.Worker
    ]

    opts = [strategy: :one_for_one, name: LibclusterCluster.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp topologies do
    [
      example: [
        strategy: Cluster.Strategy.Epmd,
        config: [
          hosts: [
            :"app@127.0.0.1",
            :"worker1@127.0.0.1",
            :"worker2@127.0.0.1"
          ]
        ]
      ]
    ]
  end
end
