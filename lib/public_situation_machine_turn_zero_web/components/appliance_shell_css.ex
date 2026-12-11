defmodule PublicSituationMachineTurnZeroWeb.ApplianceShellCSS do
  @moduledoc false
  use Phoenix.LiveView.ColocatedCSS

  @stylesheet Path.expand("../../../assets/css/appliance-shell.css", __DIR__)
  @external_resource @stylesheet
  @css File.read!(@stylesheet)

  @impl true
  def transform("style", _attrs, _body, _meta), do: {:ok, @css, []}
end
