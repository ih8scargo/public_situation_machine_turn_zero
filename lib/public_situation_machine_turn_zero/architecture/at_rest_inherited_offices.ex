defmodule PublicSituationMachineTurnZero.Architecture.AtRestInheritedOffices do
  @moduledoc "Contextual read of already registered offices from their current ordinary sources."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestTableGauge,
    BoundedStageOne,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    HornTunneling,
    InauguralComingAboard,
    OperativeAtRest,
    ResponsiveApproach,
    SeatEqualization,
    SituatedCamera
  }

  @authority "27ef012bb66181ec1409034faaea7bb6c62fe06a"
  @group %{
    "seat" => :seated,
    "seat-cushion" => :seated,
    "mixing-down-under" => :seated,
    "table" => :table,
    "working-seam" => :table,
    "ninth-perch" => :gallery,
    "gallery-floor" => :gallery,
    "groundward-cylinder" => :gallery,
    "transverse-bar" => :bar,
    "pointingable" => :bar
  }

  def read(id, sources, cards, chart) when chart in ["A", "B"] do
    case @group[id] || if(String.starts_with?(id, "ROOMING/"), do: :gallery) do
      nil ->
        {:error, "Elect a current native Thing to read its inherited offices."}

      group ->
        {:ok,
         %{
           authority: @authority,
           chart: chart,
           source: sources[id].source,
           offices: offices(group, sources, cards, chart)
         }}
    end
  end

  defp offices(:seated, sources, cards, chart) do
    air = SeatEqualization.read(cards)["airCourse"]
    phase = BoundedStageOne.phase_registration(sources)

    [
      office("Cushion", sources["seat-cushion"].source, sources["seat-cushion"].registration),
      office("Wind Bag", "SeatEqualization.read/1 · airCourse", air),
      office(
        "Mixing Region",
        sources["mixing-down-under"].source,
        sources["mixing-down-under"].registration
      ),
      office("Valve", phase.source, Map.take(phase, [:margin, :opened_yt_toward_yt])),
      office(
        "THIS ONE VOICING BOXING THING",
        "CardThreshold.source/0#/paths/c-voice",
        hd(CardThreshold.source()["paths"]["c-voice"])
      ),
      office(
        "Inkwell",
        "OperativeAtRest.seated_groundward/3 · native seated issue reference",
        OperativeAtRest.seated_groundward(cards, InauguralComingAboard.phase(cards), chart)
      )
    ]
  end

  defp offices(:table, sources, cards, _chart) do
    [
      office("Table", sources["table"].source, FurnishingSurface.ordinary_table(cards)),
      office(
        "THIS ONE OSCILLATIONING AIRINESS GAUGE",
        AtRestTableGauge.gauge().source,
        AtRestTableGauge.gauge()
      )
    ]
  end

  defp offices(:gallery, sources, cards, _chart) do
    table = FurnishingSurface.ordinary_table(cards)
    draft = FurnishingSurface.read(cards)
    file = get_in(draft, ["draftSource", "descriptor"])

    [
      office("Gallery Door", table["thresholdSource"], ResponsiveApproach.rooming(table["door"])),
      office("Gallery Floor", sources["gallery-floor"].source, sources["gallery-floor"].shapes),
      office(
        "Groundward Folder/File",
        "Grounding.ordinary_resources/6 · existing scoped writer",
        %{
          draft_origin: file && Map.take(file, ~w(source revision)),
          authorized_writer: "Groundward"
        }
      ),
      office("Hamburger", sources["groundward-cylinder"].source, %{
        native: sources["groundward-cylinder"].registration,
        waistband: AtRestBodilySection.waistband(),
        receiving_faces: nil
      })
    ]
  end

  defp offices(:bar, sources, cards, chart) do
    [
      office(
        "Horn",
        "HornTunneling.read/2 · current native signed source",
        HornTunneling.read(cards, chart)
      ),
      office(
        "Pointing-able Thing",
        sources["pointingable"].source,
        sources["pointingable"].registration
      ),
      office(
        "TAMPING",
        "SituatedCamera.read/3 · retained finite HERE aperture and TAMPING",
        SituatedCamera.read(
          Computatorium.reference(),
          ResponsiveApproach.restore(get_in(cards, ["native", "A"])),
          chart
        )
      )
    ]
  end

  defp office(name, source, witness), do: %{name: name, source: source, witness: witness}
end
