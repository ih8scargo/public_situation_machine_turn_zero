defmodule PublicSituationMachineTurnZero.Architecture.PrimitiveGeometry do
  @moduledoc "Read-only geometry for the ONE Appliance primitive registration."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFootings,
    AtRestOnOn,
    AtRestSeatBack,
    AtRestSuccessor,
    AtRestTableGauge,
    Bearingings,
    CageCensus,
    CardRelationings,
    CardThreshold,
    Computatorium,
    InscriptionResolution,
    ProjectioningManifold,
    SeventhReference,
    TheatreStanding,
    TransverseRegarding,
    UpstandingRegarding,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    LetterTransformInspection,
    MaterialRibbon,
    OpeningSliceProjection,
    RoomFromHere
  }

  import MaterialRibbon, only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2]

  def family("G01", _) do
    MaterialRibbon.prism("native-source-inspection", MaterialRibbon.triangle(0, :outgoing), 0.04)
  end

  def family("G02", c),
    do: %{census: c.shell.census, ids: Enum.map(c.shell.cells, & &1["id"]), unit: 1}

  def family("G03", c) do
    %{
      bounds: six_bounds(),
      ids: six_ids(c.shell.cells),
      unit: 1,
      landinging: VolumetricStanding.registration()["landinging"]
    }
  end

  def family("G04", _) do
    reliable = ProjectioningManifold.reliable()
    boundary = Map.take(reliable, ~w(here monitor staging))

    %{
      faces:
        Map.new(boundary, fn {id, face} ->
          region = clip(face["corners"], six_bounds())

          {id,
           %{
             native: face,
             regional: region,
             shared_area: area(region),
             overhang_area: area(face["corners"]) - area(region)
           }}
        end),
      seam: reliable["seam"],
      historical: reliable["historical"],
      correspondence: AtRestTableGauge.flats()
    }
  end

  def family("G05", c), do: %{chart: c.shell.chart, zeroeth: zeroeth(), ground: c.shell.ground}

  def family("G06", c) do
    intervals =
      c.shell.line.rail
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [from, toward] ->
        %{
          from: from.id,
          toward: toward.id,
          points: Enum.map([from.point, toward.point], &signed_point/1),
          extent: norm(sub(toward.point, from.point))
        }
      end)

    Map.put(c.shell.line, :native_intervals, intervals)
  end

  def family("G07", _) do
    model = InscriptionResolution.model()

    %{
      road: InscriptionResolution.road_identity(),
      order: ~w(THE PUBLIC SITUATION MACHINE),
      relations: model["relations"],
      twist: model["twist"],
      cages:
        Enum.map(
          InscriptionResolution.curved_cages(),
          &Map.take(&1, ~w(id word letter index source allocation interval))
        )
    }
  end

  def family("G08", _) do
    r =
      LetterTransformInspection.record(
        RoomFromHere.model(RoomFromHere.new()),
        LetterTransformInspection.new()
      )

    %{
      specimen:
        Map.take(r, [
          :issuing,
          :Regarding,
          :Door,
          :material_pose,
          :toe,
          :source_identity,
          :inscription_source,
          :allocation,
          :contract,
          :gate,
          :rays
        ]),
      opening: OpeningSliceProjection.law()
    }
  end

  def family("G09", c),
    do: %{
      things: things(c, ~w(projectioning-cross projectioning-crossing)),
      crossing: VolumetricStanding.registration()["crossing"]
    }

  def family("G10", c),
    do: %{
      table: AtRestTableGauge.table(),
      thing: c.things["table"],
      stock: Computatorium.native_world()["stock"]["cb:table"],
      stringing_sections: Computatorium.stringing_sections()
    }

  def family("G11", c) do
    limit = TransverseRegarding.limit()

    %{
      instrument: AtRestOnOn.instrument(c.things),
      seam: Computatorium.reference().seam,
      stations: Enum.map(-limit..limit, &bar_station/1)
    }
  end

  def family("G12", c), do: c.shell.wedging_needle

  def family("G13", c),
    do: %{
      things: things(c, ~w(cob tunneling-reference)),
      course: c.shell.line,
      opening_law: OpeningSliceProjection.law()
    }

  def family("G14", c),
    do: %{
      things: things(c, ~w(tunneling-reference prepared-pinning)),
      wall: TheatreStanding.referent("wall"),
      upstanding: UpstandingRegarding.prepared(),
      opening_law: OpeningSliceProjection.law()
    }

  def family("G15", c),
    do: %{
      ground: c.shell.ground,
      seat: c.shell.seat,
      things:
        things(
          c,
          ~w(seat seated-human seat-cushion seat-axle left-xt-hip right-yt-hip regarding-eye)
        ),
      stock:
        Map.take(Computatorium.native_world()["stock"], ~w(cb:seat cb:seat-back cb:square-axle))
    }

  def family("G16", c),
    do: %{
      landinging: c.shell.land,
      seventh: SeventhReference.registered_zero(c.cards),
      prospective: UpstandingRegarding.prepared()
    }

  def family("G17", c),
    do: %{
      perch: c.shell.perch,
      upper_join: Computatorium.ninth_join(),
      reciprocal: c.shell.reciprocal
    }

  def family("G18", c),
    do: %{
      things: things(c, ~w(groundward-cylinder gallery-floor six)),
      landinging: VolumetricStanding.registration()["landinging"],
      axle: VolumetricStanding.registration()["axial"]
    }

  def family("G19", c),
    do: %{
      seat_back: AtRestSeatBack.read(c.cards, c.things),
      flats: AtRestTableGauge.flats(),
      things: things(c, ~w(waistband seat-back paired-flats))
    }

  def family("G20", c),
    do: %{
      gauge: AtRestTableGauge.gauge(),
      table: AtRestTableGauge.table(),
      six_rings: c.shell.land,
      things: things(c, ~w(gauge paired-flats))
    }

  def family("G21", c), do: %{bodily: c.things["bodily-cob"], seat: c.things["seat"]}

  def family("G22", c),
    do: %{
      doors: c.shell.theatre.doors,
      roomings: things(c, Enum.map(1..8, &"ROOMING/0#{&1}")),
      pockets: CardThreshold.source()["pockets"]
    }

  def family("G23", c) do
    depths = c.shell.perch.aperture
    upper = Computatorium.ninth_join().perch
    eye = c.shell.wedging_needle.optics.eye.a
    [lo, hi] = c.shell.census["bounds"]

    Enum.map(c.corner_samples, fn row ->
      [id, _] = String.split(row["address"], "/face/", parts: 2)
      %{"indices" => indices, "faces" => faces} = CageCensus.resolve(id)
      face = Enum.find(faces, &(&1["id"] == row["address"]))

      literal =
        Enum.zip_with([indices, lo, hi], fn [index, low, high] ->
          if index == 0, do: low, else: high
        end)

      toward = row["endpoint"]
      lower = sub(toward, eye)
      higher = sub(toward, upper)

      %{
        id: row["address"],
        label: row["label"],
        source_face: face,
        endpoint: signed_point(toward),
        lower: %{
          origin: signed_point(eye),
          direction: signed_vector(eye, lower),
          finite_incidence: Enum.map(depths, &ProjectioningManifold.incidence(&1, eye, lower))
        },
        upper: %{
          origin: signed_point(upper),
          direction: signed_vector(upper, higher),
          versus_lower_plane:
            Enum.map(depths, &ProjectioningManifold.incidence(&1, upper, higher))
        },
        literal_vertex: %{
          point: signed_point(literal),
          finite_incidence:
            Enum.map(depths, &ProjectioningManifold.incidence(&1, eye, sub(literal, eye)))
        },
        mounted_receiver: nil,
        scope: "EIGHT optical comparison"
      }
    end)
  end

  def family("G24", c),
    do: %{
      things: things(c, ~w(un-vanishing projectioning-light regarding-eye)),
      optics: c.shell.wedging_needle.optics
    }

  def family("G25", c),
    do: %{
      things: things(c, ~w(lanterning-passages pointingable)),
      ordinary_event_consumer: "assets/js/at-rest-sounding.js",
      physical_output: nil
    }

  def family("G26", c),
    do: %{
      footings: AtRestFootings.read(c.cards),
      successor: AtRestSuccessor.read(c.cards, nil),
      pan: c.shell.wedging_needle.needle.station
    }

  def family("G27", c),
    do: %{
      road: InscriptionResolution.road_identity(),
      prospective: c.things["prepared-pinning"],
      standing: c.standing
    }

  def family("G28", c),
    do: %{
      standing: c.standing,
      locality: c.things["ninth-perch"].origin,
      folder: "Grounding EN-Standing-Menting Folder",
      authorized_read: "Grounding.read/1"
    }

  def family("G29", c),
    do: %{
      inaugural_cards: c.shell.cards,
      retained_offices: c.card_sources
    }

  def zeroeth, do: %{a: Bearingings.zeroeth("A"), b: Bearingings.zeroeth("B")}

  def signed_point(point) do
    b = CardRelationings.point(point, "B")
    %{a: point, b: b, inverse: CardRelationings.native_point(b, "B")}
  end

  def signed_vector(origin, vector) do
    b = sub(CardRelationings.point(add(origin, vector), "B"), CardRelationings.point(origin, "B"))
    %{a: vector, b: b}
  end

  def six_bounds, do: Computatorium.native_world()["six"]

  def within_six?([x, y, z]) do
    [[lx, ly, lz], [hx, hy, hz]] = six_bounds()
    x > lx and x < hx and y > ly and y < hy and z > lz and z < hz
  end

  def bar_station(ordinal) do
    reference = Computatorium.reference()
    points = ProjectioningManifold.reliable()["here"]["corners"]
    pose = TransverseRegarding.move_section(reference, %{bar_scan: ordinal}, points)
    source = Enum.zip_with(points, pose.inverse, &norm(sub(&1, &2)))

    %{
      id: "bar/#{ordinal}",
      ordinal: ordinal,
      grip: signed_point(pose.grip),
      degrees: pose.fold,
      points: Enum.map(pose.points, &signed_point/1),
      inverse_residual: Enum.max(source)
    }
  end

  defp things(c, ids), do: Map.take(c.things, ids)

  defp six_ids(cells) do
    for cell <- cells, within_six?(cell["center"]), do: cell["id"]
  end

  defp clip(points, [low, high]) do
    Enum.reduce(0..2, points, fn axis, polygon ->
      polygon
      |> clip_plane(axis, Enum.at(low, axis), 1)
      |> clip_plane(axis, Enum.at(high, axis), -1)
    end)
  end

  defp clip_plane([], _, _, _), do: []

  defp clip_plane(points, axis, limit, side) do
    previous = [List.last(points) | Enum.drop(points, -1)]

    Enum.zip_with(previous, points, fn a, b ->
      first = side * (Enum.at(a, axis) - limit)
      last = side * (Enum.at(b, axis) - limit)

      case {first >= 0, last >= 0} do
        {true, true} -> [b]
        {false, false} -> []
        {true, false} -> [add(a, scale(sub(b, a), first / (first - last)))]
        {false, true} -> [add(a, scale(sub(b, a), first / (first - last))), b]
      end
    end)
    |> Enum.concat()
  end

  defp area([]), do: 0.0

  defp area([origin | path]) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] -> norm(cross(sub(a, origin), sub(b, origin))) / 2 end)
    |> Enum.sum()
  end
end
