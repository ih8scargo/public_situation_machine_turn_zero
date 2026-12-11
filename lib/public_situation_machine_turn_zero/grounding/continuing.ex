defmodule PublicSituationMachineTurnZero.Grounding.Continuing do
  @moduledoc false

  use GenServer

  alias PublicSituationMachineTurnZero.Grounding

  @interval 400

  def start_link(_opts), do: GenServer.start_link(__MODULE__, :idle, name: __MODULE__)

  @impl true
  def init(:idle) do
    schedule()
    {:ok, :idle}
  end

  @impl true
  def handle_info(:advance, :idle) do
    Grounding.run_due(DateTime.utc_now())
    schedule()
    {:noreply, :idle}
  end

  defp schedule, do: Process.send_after(self(), :advance, @interval)
end
