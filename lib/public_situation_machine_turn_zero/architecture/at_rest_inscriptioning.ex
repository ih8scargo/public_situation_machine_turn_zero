defmodule PublicSituationMachineTurnZero.Architecture.AtRestInscriptioning do
  @moduledoc "Signed local readings in the ordinary NINTH Regard."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBoundedFurnishing,
    CardThreshold,
    CardRelationings,
    Computatorium,
    CubicalFaceRegistration,
    InscriptionResolution,
    NinthPerch,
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
        "BY ONE EXTENT is the appointed succession. The landmarks retain their own measurements."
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
      succession: embodied_succession(chart, three, seam),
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
        # The appointed succession has its own office. This landmark set has no ONE-extent measurement.
        one_extent: nil
      },
      tamping: %{
        source: "SituatedCamera.tamping_comparison/3",
        square: square.center,
        tamp: tamp.center
      }
    }
  end

  defp embodied_succession(chart, three, seam) do
    [ground, seat | _] = Computatorium.vertical_rail().stations
    table = get_in(CardThreshold.source(), ["tongue", "cup", "centers", "tableSurface"])
    measures = Computatorium.measures()

    %{
      extent: measures.re_step,
      here_half: measures.re_step_here,
      across_half: measures.re_step_over_across,
      computatorium: %{
        here: "UP FOUR extents FROM HERE for standing",
        there:
          "Regarding TOWARD FOUR extents FROM OVER ACROSS THERE for Projectioning TOWARD HERE",
        tail: "PIN the TAIL toward its standing, pointing toward the HEAD",
        limit:
          "The signed FOUR-by-FOUR read and same-occasion Tail and Head receipt remain to be qualified."
      },
      offices:
        Enum.map(
          [
            {"zero", "FROM Groundward ZERO", ground.source, [ground.point],
             "Groundward reference for the first XT travel."},
            {"one", "TOWARD seated ONE", seat.source, [seat.point],
             "Seated contact stands at the Traversaling Seat center. Occupied Cushion support remains held."},
            {"two", "Regarding through the Projectioning Cross at TWO",
             "TheatreStanding.referent/1 · projectioning-cross",
             [TheatreStanding.referent("projectioning-cross")],
             "The Cross particularizes the signed prospective LOCK."},
            {"three", "IN-Stringing-Mentings through THREE",
             three.source <> " · ProjectioningManifold.reliable/0 · working S-E-A-M",
             [three.point, seam],
             "Rail THREE and the working S-E-A-M retain distinct addresses."},
            {"wall", "UP OVER ACROSS the RE-STEPPING Wall", "TheatreStanding.referent/1 · wall",
             [TheatreStanding.referent("wall")],
             "Fitted passage and same-occasion transfer remain held."},
            {"ninth", "Regarding OVER ACROSS THERE FROM UP UPON the NINTH", "NinthPerch.origin/0",
             [NinthPerch.origin()], "Registered NINTH origin for Regarding."},
            {"table", "Resolutioning FROM UP UPON the Table",
             "twentieth-c-relationings.json#/tongue/cup/centers/tableSurface", [table],
             "Regarding FROM HERE OVER ACROSS TOWARD THERE. The mounted onward receiver remains held."}
          ],
          fn {id, office, source, points, limit} ->
            %{
              id: id,
              office: office,
              source: source,
              signed: Enum.map(points, &signed(&1, chart)),
              limit: limit
            }
          end
        )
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
      closed: Keyword.get(opts, :closed, false),
      discussion: working_inscriptioning(id)
    }
  end

  defp working_inscriptioning("here"),
    do: %{
      wording:
        "THIS ONE CONSTITUTIONING HUMAN MACHINE PIECE STANDS UP FROM ZERO, FROM ONE, FROM HERE.",
      what_for: "Regard the Groundward origin alongside the distinct Seat reference."
    }

  defp working_inscriptioning("seat"),
    do: %{
      wording:
        "THIS ONE CONSTITUTIONING HUMAN MACHINE PIECE SITS FROM ONE UP TO THREE FROM HERE.",
      what_for:
        "Read seated support FROM DOWN UNDER while UPSTANDING and the Ray FOR Regarding persist."
    }

  defp working_inscriptioning("there"),
    do: %{
      wording:
        "THIS ONE CONSTITUTIONING HUMAN MACHINE PIECE STANDS UP THREE EXTENTS OVER THE GROUND FROM HERE.",
      what_for:
        "Regard FROM TWO TOWARD FOUR through the reciprocal chart while retaining the Camera and Seat."
    }

  defp working_inscriptioning(_), do: nil

  @doc "Lay out a small protected specimen on the existing prepared helical course."
  def cages(%{spatial: spatial}, chart, divisions \\ 4) when divisions in [4, 8] do
    # Transport the source order over the inherited occupied-course comparison.
    # This prepared band does not appoint a mount or permit N18/M19 passage.
    path = Enum.map(spatial, & &1.a)

    developed =
      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)

    transported = InscriptionResolution.transport(path, developed, divisions)

    transported
    |> InscriptionResolution.cages(nil)
    |> Enum.filter(&(&1["id"] in @glyphs))
    |> Enum.map(&cage(&1, chart))
  end

  @doc "Read the NINTH specimen through its own transported carrier and exact face registry."
  def transported_cage(roundabout, chart, id, divisions \\ 4)
      when chart in ~w(A B) and id in @glyphs do
    roundabout
    |> cages(chart, divisions)
    |> Enum.find(&(&1["id"] == id))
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
      face_registration: CubicalFaceRegistration.read(cage, chart),
      invariants: ~w(CI-101 CI-102 CI-136 CI-142),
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
