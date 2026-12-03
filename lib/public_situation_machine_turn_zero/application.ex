defmodule PublicSituationMachineTurnZero.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      private_gallery() ++
        [
          PublicSituationMachineTurnZeroWeb.Telemetry,
          PublicSituationMachineTurnZero.Repo,
          {DNSCluster,
           query:
             Application.get_env(:public_situation_machine_turn_zero, :dns_cluster_query) ||
               :ignore},
          {Phoenix.PubSub, name: PublicSituationMachineTurnZero.PubSub}
        ] ++
        private_holdings() ++
        [
          Place,
          {PublicSituationMachineTurnZero.Refolding.MemoryStore,
           name: PublicSituationMachineTurnZero.Refolding.MemoryStore},
          PublicSituationMachineTurnZeroWeb.Endpoint
        ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PublicSituationMachineTurnZero.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp private_gallery do
    case Application.get_env(:public_situation_machine_turn_zero, :private_machine) do
      settings when is_list(settings) ->
        [PublicSituationMachineTurnZero.Architecture.HistoricalGallery]

      _ ->
        []
    end
  end

  defp private_holdings do
    if is_list(Application.get_env(:public_situation_machine_turn_zero, :private_machine)),
      do: [PublicSituationMachineTurnZero.Grounding.Continuing],
      else: []
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PublicSituationMachineTurnZeroWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
