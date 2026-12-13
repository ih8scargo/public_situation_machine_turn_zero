defmodule PublicSituationMachineTurnZero.Architecture.AtRestInscriptioning do
  @moduledoc "Signed local readings in the ordinary NINTH Regard."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBoundedFurnishing,
    CardRelationings,
    Computatorium,
    InscriptionResolution,
    ProjectioningManifold,
    SituatedCamera,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @here_source "ProjectioningManifold.reliable/0 · here · working S-E-A-M"
  @coil_source "operating-witness.json#/assembly/coil"
  @glyphs ~w(inscription-letter-17 inscription-letter-18 inscription-letter-19)
  @signed_phrase "HERE HERE stands FROM HERE, OVER ACROSS FROM THERE, throughby standing UP FROM HERE, OVER ACROSS FROM THERE, UP UPON THIS ONE HERE SQUARE FROM HERE, BY ONE EXTENT FROM HERE."

  def binding(%{folder: %{"id" => folder}, file: %{path: path, descriptor: descriptor}}, %{
        identity: :recognized,
        context: context,
        cards: cards
      }) do
    %{
      folder: folder,
      path: path,
      file: Map.take(descriptor, ~w(id label source revision folder)),
      source: context.selected.source,
      geometry: context.geometry_revision,
      standing: context.standing.turn,
      bearing: (TheatreStanding.current_turn(cards) || %{})["bearing"]
    }
  end

  def binding(_groundward, _assigns), do: nil

  def localities(sources, cards, holding, chart, binding) do
    reliable = ProjectioningManifold.reliable()
    here = reliable["here"]
    [edge_from, edge_toward] = reliable["seam"]
    seam = scale(add(edge_from, edge_toward), 0.5)
    three = Enum.find(Computatorium.vertical_rail().stations, &(&1.index == 3))
    %{registration: toy} = AtRestBoundedFurnishing.toy_practice()
    tamping = SituatedCamera.tamping_reference(cards, sources, holding)
    square = SituatedCamera.tamping_comparison(tamping, "square", chart)
    tamp = SituatedCamera.tamping_comparison(tamping, "tamp", chart)
    slate = toy.slate
    seat = sources["seat-cushion"]
    gallery = sources["gallery-floor"]

    cues = [
      cue(
        "here",
        "Standing Bearinging · HERE HERE",
        @here_source,
        here["corners"],
        chart,
        ~w(CI-002 CI-008 CI-044 CI-050 CI-129),
        "Signed HERE Square for Regarding. Bodily support is separately qualified.",
        closed: true
      ),
      cue(
        "there",
        "Regarding Bearinging throughby THERE THERE",
        three.source,
        [here["center"], three.point, seam],
        chart,
        ~w(CI-003 CI-045 CI-080 CI-089 CI-129),
        "THREE and working S-E-A-M are signed comparisons. BY ONE EXTENT requires the exact FROM, THROUGH and receiving TOWARD."
      ),
      cue(
        "seat",
        "FROM DOWN UNDER FROM HERE · Seat",
        seat.source,
        [seat.origin],
        chart,
        ~w(CI-013 CI-017 CI-021 CI-123),
        "The Seat Pan refusal is intentional. Loaded Cushion and both physical XT attachments remain held."
      ),
      prepared_cue("near", "Take the prepared near Square first", toy.near, chart),
      prepared_cue(
        "crossing",
        "Take the prepared Crossing after the near Square",
        toy.crossing,
        chart
      ),
      cue(
        "slate",
        "Continue this File upon the Slate",
        "Storybooking.registration/2 · " <> slate.id,
        [slate.point],
        chart,
        ~w(CI-021 CI-032 CI-040 CI-093),
        "Prepared Slate requires both purchases. Native TAMPING and the existing String keep their signed references."
      ),
      cue(
        "gallery",
        "Gallery Floor · FROM WITHIN the elected Folder",
        gallery.source,
        hd(gallery.shapes).points,
        chart,
        ~w(CI-049 CI-093 CI-097 CI-128),
        "The surveyed floor is available. Locative LOCK and material Confirmationing are distinct."
      )
    ]

    %{
      phrase: @signed_phrase,
      chart: chart,
      binding: binding,
      cues: cues,
      three: %{
        station: three.id,
        here: signed(here["center"], chart),
        point: signed(three.point, chart),
        seam: signed(seam, chart),
        seam_endpoints: Enum.map(reliable["seam"], &signed(&1, chart)),
        distances: [
          norm(sub(seam, here["center"])),
          norm(sub(three.point, here["center"])),
          norm(sub(seam, three.point))
        ],
        one_extent: nil
      },
      tamping: %{
        source: "SituatedCamera.tamping_comparison/3",
        square: square.center,
        tamp: tamp.center
      }
    }
  end

  defp prepared_cue(id, label, face, chart) do
    [u, v] = face["half_spans"]

    corners =
      Enum.map([{-u, -v}, {u, -v}, {u, v}, {-u, v}], fn {x, y} ->
        add(face["origin"], add(scale(face["u"], x), scale(face["v"], y)))
      end)

    cue(
      id,
      label,
      "Storybooking.registration/2 · " <> face["id"],
      corners,
      chart,
      ~w(CI-040 CI-093 CI-097),
      "Prepared authenticated purchase only. The exact phase, finite receiver and signed File are required.",
      closed: true
    )
  end

  defp cue(id, label, source, points, chart, invariants, limit, opts \\ []) do
    %{
      id: id,
      label: label,
      source: source,
      native: points,
      signed: Enum.map(points, &signed(&1, chart)),
      invariants: invariants,
      limit: limit,
      closed: Keyword.get(opts, :closed, false)
    }
  end

  @doc "Lay out a small protected specimen on the existing prepared helical course."
  def cages(%{spatial: spatial}, chart) do
    # Transport the source order over the inherited occupied-course comparison.
    # This prepared band does not appoint a mount or permit N18/M19 passage.
    path = Enum.map(spatial, & &1.a)

    developed =
      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)

    transported = InscriptionResolution.transport(path, developed, 4)

    transported
    |> InscriptionResolution.cages(nil)
    |> Enum.filter(&(&1["id"] in @glyphs))
    |> Enum.map(&cage(&1, chart))
  end

  defp cage(cage, chart) do
    layout = cage["native"]
    %{"point" => anchor, "basis" => [tangent, across, normal]} = layout["glyph"]
    edges = layout["materialFace"]
    middle = div(length(edges), 2)
    [left, right] = Enum.at(edges, middle)
    [start, _center, finish] = Enum.slice(layout["centerline"], middle - 1, 3)
    span = min(norm(sub(finish, start)), norm(sub(right, left)))
    section = layout["centerline"] |> Enum.at(middle)
    offset = dot(sub(anchor, section), across)

    Map.merge(Map.take(cage, ~w(id index letter word interval)), %{
      source: cage["source"],
      carrier: @coil_source,
      invariants: ~w(CI-038 CI-078 CI-081 CI-103),
      native: %{anchor: anchor, edges: edges, basis: [tangent, across, normal]},
      signed: %{
        anchor: signed(anchor, chart),
        edges: Enum.map(edges, fn pair -> Enum.map(pair, &signed(&1, chart)) end),
        basis:
          Enum.map(
            [tangent, across, normal],
            &sub(signed(add(anchor, &1), chart), signed(anchor, chart))
          )
      },
      span: span,
      transverse_offset: offset,
      refusal:
        "Prepared helical specimen. Finite supported same-Letter passage and axial mount remain held."
    })
  end

  defp signed(point, chart), do: CardRelationings.point(point, chart)
end
