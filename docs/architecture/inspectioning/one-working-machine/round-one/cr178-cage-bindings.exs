# Run with mix run --no-start from an exact executable checkout.
defmodule CR178CageBindings do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    CardThreshold,
    GroundwardUpstanding,
    HelicalNext,
    InscriptionResolution,
    PrimitiveRegistration,
    ProjectioningLaw,
    ProjectioningLawU13,
    RailContinuity,
    SeventhReference
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  def run(build, prior, survey, stationing) do
    cells = CageCensus.inventory()
    summary = CageCensus.summary(cells)
    context = %{build: build, geometry_revision: summary["sourceDigest"], standing: :prepared}
    eq!(CageCensus.address_ids(), Enum.map(cells, & &1["id"]))
    eq!(length(cells), 512)

    addresses =
      for cell <- cells do
        id = cell["id"]
        [x, y, z] = cell["indices"]
        near!(cell["center"], [x + 1, y + 0.5, z - 6])
        near!(cell["center"], cell["inverseToA"])
        for chart <- ["A", "B"], do: eq!(read!(id, chart, context).geometry, cell)
        [id, cell["center"], cell["frameB"]]
      end

    partitions =
      for {axis, offset} <- [{"X", 0}, {"Z", 2}], into: %{} do
        layers = Enum.frequencies_by(cells, &Enum.at(&1["indices"], offset))
        eq!(layers, Map.new(0..7, &{&1, 64}))
        {axis, %{negative: [0, 1, 2, 3], positive: [4, 5, 6, 7], cells_each: 256}}
      end

    faces = Enum.flat_map(cells, & &1["faces"])
    eq!(length(faces), 3072)
    eq!(length(Enum.uniq_by(faces, & &1["id"])), 3072)

    for face <- faces do
      [u, v, normal] = face["basis"]
      near!(cross(u, v), normal)

      for {chart, origin, basis} <- [
            {"A", face["origin"], face["basis"]},
            {"B", face["originB"], face["basisB"]}
          ] do
        reading = read!(face["id"], chart, context)
        eq!(reading.geometry, face)
        near!(reading.frame.selected.origin, origin)
        Enum.zip_with(reading.frame.selected.basis, basis, &near!/2)
        eq!(reading.consequential.approved_by_this_read, false)
      end
    end

    groups = faces |> Enum.group_by(& &1["interface"]) |> Enum.sort()
    eq!(Enum.frequencies_by(groups, fn {_, sides} -> length(sides) end), %{1 => 384, 2 => 1344})
    interfaces = Enum.map(groups, &interface!/1)
    eq!(CageCensus.resolve("EIGHT/8/0/0"), nil)

    eq!(
      PrimitiveRegistration.read(
        %{"revision" => build, "chart" => "A", "id" => "EIGHT/0/0/0/face/X/0"},
        context
      ),
      {:error, :unregistered_cell_or_face}
    )

    eq!(
      PrimitiveRegistration.read(
        %{"revision" => "previous", "chart" => "A", "id" => "EIGHT/0/0/0"},
        context
      ),
      {:error, :stale_revision}
    )

    eq!(
      PrimitiveRegistration.read(
        %{"revision" => build, "chart" => "foreign", "id" => "EIGHT/0/0/0"},
        context
      ),
      {:error, :unregistered_chart}
    )

    %{
      executable: build,
      census: summary,
      address_columns: ["address", "A center", "B center"],
      addresses: addresses,
      partitions: partitions,
      interface_columns: [
        "interface",
        "ordered directed face IDs",
        "A origin",
        "forward and inverse"
      ],
      interfaces: interfaces,
      native_address_reads: 2 * (length(cells) + length(faces)),
      motor: motor!(prior["cards"]),
      ordered_half: half!(),
      stationing: stationing!(stationing),
      helix: helix!(),
      zero: zero!(),
      law: law!(),
      road_gauge: road!(survey["roadGauge"])
    }
  end

  defp read!(id, chart, context) do
    {:ok, reading} =
      PrimitiveRegistration.read(
        %{
          "revision" => context.build,
          "geometry_revision" => context.geometry_revision,
          "chart" => chart,
          "id" => id
        },
        context
      )

    reading
  end

  defp interface!({id, [outside]}) do
    eq!(
      [outside["opposite"], outside["neighbor"], outside["forward"], outside["inverse"]],
      [nil, nil, nil, nil]
    )

    [id, [outside["id"]], outside["origin"], nil]
  end

  defp interface!({id, sides}) do
    [first, second] = Enum.sort_by(sides, & &1["id"])

    for {from, toward} <- [{first, second}, {second, first}] do
      eq!(from["opposite"], toward["id"])
      eq!(from["neighbor"], hd(String.split(toward["id"], "/face/")))
      near!(from["origin"], toward["origin"])
      near!(List.last(from["basis"]), scale(List.last(toward["basis"]), -1))
      eq!(from["forward"], toward["inverse"])

      for point <- [from["origin"] | from["corners"]] do
        uvn = CardThreshold.chart(point, from["origin"], from["basis"])
        translated = Enum.map(from["forward"], &dot(&1, uvn))
        eq!(Enum.map(toward["inverse"], &dot(&1, translated)), uvn)
        near!(CardThreshold.resolve(translated, toward["origin"], toward["basis"]), point)
      end
    end

    [id, [first["id"], second["id"]], first["origin"], first["forward"]]
  end

  defp motor!(filed) do
    initial = CardMotor.initial()
    pairs = Map.new(filed, &{{&1["chart"], &1["ordinal"]}, &1})

    for {chart, role} <- [{"A", :ft}, {"B", :tf}], n <- 0..9 do
      {:ok, held} = CardMotor.command(initial, role, "card", %{"ordinal" => n})
      view = CardMotor.view(held, chart)
      prior = Map.fetch!(pairs, {chart, n})
      eq!(view.card["id"], prior["id"])
      eq!(view.counterpart["id"], prior["reciprocalReturn"])
      eq!(view.previous && view.previous["id"], prior["previous"])

      for path <- view.card["paths"], point <- path do
        near!(
          point,
          point |> CardRelationings.point(chart) |> CardRelationings.native_point(chart)
        )
      end

      if n < 9 do
        {:ok, next} = CardMotor.command(held, role, "next", %{})
        eq!(CardMotor.view(next, chart).card["id"], Map.fetch!(pairs, {chart, n + 1})["id"])
      else
        {:error, _} = CardMotor.command(held, role, "next", %{})
      end

      {:ok, returned} = CardMotor.command(held, role, "return", %{})
      eq!(CardMotor.view(returned, chart).card["id"], view.card["id"])

      %{
        id: view.card["id"],
        chart: chart,
        ordinal: n,
        previous: view.previous && view.previous["id"],
        next: prior["next"],
        reciprocal: view.counterpart["id"],
        originating_source: prior["authoredSource"],
        subject_source: prior["subjectSource"],
        signed_interval: prior["indexedInterval"],
        scope: "native Card, adjacent Regarding and ordinary view Return",
        installed_law: nil
      }
    end
  end

  defp half! do
    a = GroundwardUpstanding.plate("A").prepared_step
    b = GroundwardUpstanding.plate("B").prepared_step
    eq!(Enum.map(a.order, & &1.id), ["half-here", "half-across"])
    eq!(a.order, b.order)

    for {from, across} <- Enum.zip(a.points, b.points) do
      near!(from, CardRelationings.native_point(across, "B"))
    end

    [from, joint, toward] = a.points
    near!(norm(sub(joint, from)), 0.5)
    near!(norm(sub(toward, joint)), 0.5)
    near!(a.developed, 1)
    near!(a.chord, :math.sqrt(0.5))
    cards = CardMotor.initial()
    rail_a = RailContinuity.read(cards, "A")
    rail_b = RailContinuity.read(cards, "B")
    near!(rail_a.pittoning, CardRelationings.native_point(rail_b.pittoning, "B"))
    eq!(rail_a.current, nil)

    %{
      a: a,
      b: b,
      return_a: Enum.reverse(a.points),
      return_b: Enum.reverse(b.points),
      rail_pittoning: %{a: rail_a.pittoning, b: rail_b.pittoning, current: rail_a.current}
    }
  end

  defp stationing!(%{"VII" => vii, "plate" => plate}) do
    forward = vii["forward"]
    eq!(Enum.map(forward, & &1["index"]), [24, 25, 26, 27])
    eq!(vii["reverse"], Enum.reverse(forward))

    for station <- forward ++ [vii["boundary28"]] do
      near!(station["A"], CardRelationings.native_point(station["B"], "B"))
    end

    runs = Enum.zip_with(forward, tl(forward), &sub(&2["A"], &1["A"]))
    near!(Enum.sum(Enum.map(runs, &norm/1)), vii["chordLength"])
    near!(3 * 1.3 * :math.pi() / 16, vii["developedCircular"])
    eq!(vii["boundary28"]["index"], 28)
    eq!(vii["nativeCardBinding"], nil)
    [six, four] = plate["spans"]
    near!(six * four, 24)

    %{
      vii: vii,
      plate_marks: plate["exampleMarks"],
      plate_area: 24,
      plate_diagonal: :math.sqrt(52)
    }
  end

  defp helix! do
    reference = HelicalNext.reference()
    a = HelicalNext.regarding(reference, "A")
    b = HelicalNext.regarding(reference, "B")
    eq!(Enum.map(a.stations, & &1.index), Enum.to_list(0..16))
    eq!(a.station_step.degrees, 45)

    for {first, other} <- Enum.zip(a.stations, b.stations) do
      near!(first.point.a, CardRelationings.native_point(other.point.regarded, "B"))
      eq!(HelicalNext.regarding_station(reference, "B", first.index).station, other)
    end

    for index <- 0..8 do
      origin = Enum.at(a.stations, index).point.a
      next = Enum.at(a.stations, index + 8).point.a
      near!(sub(next, origin), reference.next_pitch)
    end

    eq!(HelicalNext.regarding_station(reference, "A", 17), nil)

    %{
      source: reference.source,
      pitch: reference.next_pitch,
      degrees: a.station_step.degrees,
      stations:
        Enum.zip_with(a.stations, b.stations, &%{index: &1.index, a: &1.point, b: &2.point}),
      gauge_binding: reference.gauge_station_binding
    }
  end

  defp zero! do
    %{"A" => a, "B" => b} = SeventhReference.registered_zero(CardMotor.initial())
    eq!({a.zero.qualified, b.zero.qualified}, {true, true})

    eq!(
      SeventhReference.ordered_zero(0, Enum.reverse(a.bar.points), a.bar.points).qualified,
      false
    )

    eq!(a.remainder, b.remainder)

    %{
      registered_bar: %{a: a.bar, b: b.bar},
      cubical: %{a: a.cubical, b: b.cubical},
      remainder: a.remainder
    }
  end

  defp law! do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(sources)
    law = ProjectioningLaw.read(phase)
    letters = InscriptionResolution.letters()
    [n, m] = Enum.slice(law.catalogue.letters, 17, 2)
    eq!({n.id, m.id}, {"inscription-letter-18", "inscription-letter-19"})
    eq!(law.opening.registered_boundary, 18 / 25)
    {:error, holds} = ProjectioningLaw.require_integrated(law)

    swapped = List.replace_at(letters, 12, Enum.at(letters, 4))

    {:error, [_]} =
      phase |> ProjectioningLaw.read(swapped) |> ProjectioningLaw.require_integrated()

    u13 = u13!(law.catalogue, letters)

    %{
      u13: u13,
      boundary: law.opening.registered_boundary,
      ordered_register: Enum.map(law.catalogue.letters, & &1.id),
      half_turn: law.half_turn,
      extent_correspondence: law.extent_correspondence,
      physical_qualification: holds,
      pan_margin: phase.margin
    }
  end

  defp u13!(catalogue, letters) do
    if Code.ensure_loaded?(ProjectioningLawU13) do
      u = apply(ProjectioningLawU13, :read, [catalogue, letters])
      eq!(apply(ProjectioningLawU13, :registered?, [u]), true)
      eq!(apply(ProjectioningLawU13, :registered?, [%{u | id: u.contrary.id}]), false)
      eq!(u.normalized_center, 0.5)
      eq!(u.locking.remainder, 45)
      near!(norm(u.locking.direction), 3 * :math.sqrt(2))

      Map.take(u, [
        :id,
        :authority,
        :normalized_center,
        :civic_cage,
        :center,
        :cage_center,
        :zeroeth,
        :tines,
        :native_tines,
        :historical_return,
        :actual_return,
        :locking,
        :charts
      ])
    else
      %{
        id: "inscription-letter-13",
        scope: "civic Cage read",
        cage: InscriptionResolution.curved_cage("inscription-letter-13")
      }
    end
  end

  defp road!(road) do
    nearest = road["nearest"]
    miss = norm(sub(nearest["roadA"], nearest["gaugeA"]))
    near!(miss, nearest["distance"])

    for operand <- road["transforms"] do
      from = operand["roadOriginA"]
      basis = operand["roadFrameA"]
      gauge = road["gaugeOriginA"]
      receiving = road["gaugeFrameA"]
      source_to_gauge = Enum.map(receiving, fn axis -> Enum.map(basis, &dot(axis, &1)) end)
      translation = CardThreshold.chart(from, gauge, receiving)
      Enum.zip_with(source_to_gauge, operand["matrix"], &near!/2)
      near!(translation, operand["translation"])

      for point <- [nearest["roadA"], nearest["gaugeA"]] do
        local = CardThreshold.chart(point, from, basis)
        projected = Enum.zip_with(source_to_gauge, translation, &(dot(&1, local) + &2))
        near!(projected, CardThreshold.chart(point, gauge, receiving))
        near!(CardThreshold.resolve(projected, gauge, receiving), point)
      end
    end

    %{
      distance: miss,
      nearest: nearest,
      transforms: road["transforms"],
      receiving_address: road["receivingAddress"],
      station_arrival: road["stationArrival"]
    }
  end

  defp eq!(actual, expected) do
    if actual != expected, do: raise("Expected #{inspect(expected)}, received #{inspect(actual)}")
  end

  defp near!(actual, expected) when is_list(actual) and is_list(expected) do
    eq!(length(actual), length(expected))
    Enum.zip_with(actual, expected, &near!/2)
  end

  defp near!(actual, expected) do
    if abs(actual - expected) > 1.0e-9, do: eq!(actual, expected)
  end
end

[build, prior_path, survey_path, stationing_path, output] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)

read = fn spec ->
  {data, 0} = System.cmd("git", ["show", spec])
  Jason.decode!(data)
end

prior = read.(prior_path)
survey = read.(survey_path)
stationing = read.(stationing_path)
evidence = CR178CageBindings.run(build, prior, survey, stationing)
File.write!(output, Jason.encode!(evidence) <> "\n")

IO.puts(
  "CR-178: #{evidence.native_address_reads} signed native address reads, 20 Motor faces, 17 helical stations, ZERO, Law and finite Gauge miss"
)
