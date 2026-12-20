defmodule PublicSituationMachineTurnZero.Architecture.AtRestWall do
  @moduledoc "Finite references for an elected Seat-back view. Never a mounting or motion event."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestStorybooking,
    SameMaterialSource,
    EncompassingCards,
    SituatedCamera,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]

  # Invoked only after the signed owner and finite Pocketing election.
  def bind(wall, cards, sources, holding) do
    tamp = SituatedCamera.tamping_reference(cards, sources, holding)

    acquired =
      with %{turn: %{"ship" => ^holding}, binding: %{turn: turn}} <-
             SameMaterialSource.read(cards),
           %{turn: ^turn, phase: %{}} = cob <- AtRestStorybooking.cob(cards, "A") do
        Map.take(cob, [:turn, :opening, :phase, :pin, :head, :tail, :reference, :yt_toward_yt])
      else
        _ -> nil
      end

    Map.merge(wall, %{
      cob: acquired,
      tamping: Map.new(tamp.frames, fn {name, frame} -> {name, Enum.take(frame.boundary, 4)} end),
      pointing: tamp.pointingable,
      cage: Enum.take(hd(sources["letter-cage"].shapes).points, 4),
      tunnel: hd(sources["tunneling-reference"].shapes).points,
      doors: Map.new(for {"ROOMING/" <> _ = id, t} <- sources, do: {id, hd(t.shapes).points}),
      bar: AtRestOnOn.instrument(sources).bar.endpoints,
      cards: EncompassingCards.index(),
      facet_assignment: nil
    })
  end

  def read(sources, reference, approach) do
    instrument = AtRestOnOn.instrument(sources)
    native = reference.charts["A"]
    body = EmbodiedRegarding.read(native.pivot, native.monitor, nil, "A")

    ray = fn r ->
      %{origin: r["origin"], direction: r["direction"], source: "EmbodiedRegarding.read/4"}
    end

    widths = ProjectioningManifold.aperture_widths(ray.(body["eye"]), ray.(body["light"]), "A")
    reliable = ProjectioningManifold.reliable()

    poses =
      for step <- [-1, 0, 1] do
        frame = FurnishingSurface.geometry(step)
        # Corresponding addresses start on the shared seam and go down.
        [a, b, c, d] = frame.pivot_lower

        %{
          step: step,
          degrees: frame.pivot,
          lower: [d, c, b, a],
          upper: frame.pivot_upper,
          seam: frame.seam
        }
      end

    room = ResponsiveApproach.rooming_section(approach)

    table = fn state ->
      Map.put(ResponsiveApproach.table_section(state, room), :degrees, state.table_tilt)
    end

    tip = fn delta ->
      table.(ResponsiveApproach.command(approach, "tip-table", %{"delta" => delta}))
    end

    point = &CardRelationings.point(&1, "B")
    zero = point.([0, 0, 0])

    %{
      axes: Computatorium.axes(),
      screen: reliable["monitor"]["center"],
      screen_source: "ProjectioningManifold.reliable/0#/monitor",
      face_sources: Map.new(widths.faces, fn {key, face} -> {key, face.source} end),
      extent: Computatorium.measures().contiguous_square,
      faces: Map.new(widths.faces, fn {key, face} -> {key, face.corners} end),
      crossing: instrument.crossing,
      circuits:
        Map.new(~w(A B), fn side ->
          {side, ProjectioningManifold.crossing_regard(sources["projectioning-crossing"], side)}
        end),
      fixed: %{eye: instrument.eye, light: instrument.light},
      rays: widths.rays,
      seam: reliable["seam"],
      guide: reliable["guide"],
      here: reliable["here"]["corners"],
      staging: reliable["staging"]["corners"],
      poses: poses,
      body: Map.take(body, ~w(hips seat sacral)),
      zero: TraversalingPurchase.medium()["zero"],
      table: Computatorium.registration().optics.structural_table,
      reciprocal: %{
        origin: zero,
        axes: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &sub(point.(&1), zero))
      },
      table_poses: %{current: table.(approach), flat: tip.(-90), raised: tip.(90)},
      table_hinge: nil,
      station_arrival: nil
    }
  end
end
