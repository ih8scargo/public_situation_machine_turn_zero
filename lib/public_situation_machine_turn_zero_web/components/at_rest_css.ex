defmodule PublicSituationMachineTurnZeroWeb.AtRestCSS do
  @moduledoc false
  use Phoenix.LiveView.ColocatedCSS

  @stylesheet Path.expand("../../../assets/css/at_rest.css", __DIR__)
  @external_resource @stylesheet
  @css File.read!(@stylesheet)

  @impl true
  def transform("style", _attrs, _body, _meta), do: {:ok, @css, []}
end
