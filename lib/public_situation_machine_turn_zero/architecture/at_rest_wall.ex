defmodule PublicSituationMachineTurnZero.Architecture.AtRestWall do
  @moduledoc "Finite references for an elected Seat-back view. Never a mounting or motion event."

  alias PublicSituationMachineTurnZero.Architecture.{
    InauguralComingAboard,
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

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, add: 2, scale: 2, dot: 2, cross: 2, norm: 1, unit: 1]

  # Bind placed and source boundaries separately. This is a coordinate
  # registration for Regarding only, never an installation or a shared debit.
  def seated(sources) do
    m = TraversalingPurchase.medium()
    s = sources["regarding-eye"].origin
    w = sources["projectioning-cross"].origin
    p = m["sacral"]
    [px, _, pz] = p
    floor = [px, 0, pz]
    table = Computatorium.registration().optics.structural_table
    ground = m["zero"]

    squares =
      for sq <- CardRelationings.source()["squares"] do
        placed = Enum.take(sq["boundary"], 4)
        original = Enum.take(sq["sourceBoundary"] || placed, 4)
        {a, b} = {hd(placed), Enum.at(placed, 2)}
        center = scale(add(a, b), 0.5)

        %{
          id: sq["id"],
          placed: placed,
          original: original,
          center: center,
          b: Enum.map(original, &CardRelationings.point(&1, "B")),
          source_from_two: ProjectioningManifold.incidence(original, s, sub(w, s)),
          groundward: sub(center, ground),
          table: sub(center, table),
          from_two: ProjectioningManifold.incidence(placed, s, sub(w, s)),
          toward_two: ProjectioningManifold.incidence(placed, w, sub(s, w))
        }
      end

    screen = Enum.find(squares, &(&1.id == "monitor-FOUR-projected-HERE"))
    [a, b, c, d] = screen.placed
    n = unit(cross(sub(b, a), sub(d, a)))

    measure = fn from, toward ->
      delta = sub(toward, from)
      signed = dot(delta, n)
      across = sub(delta, scale(n, signed))

      %{
        from: from,
        toward: toward,
        vector: delta,
        unit: unit(delta),
        extent: norm(delta),
        normal: signed,
        transverse: across,
        plane_angle: degrees(abs(signed), norm(across)),
        signed_angle: degrees(signed, norm(across)),
        normal_angle: degrees(norm(across), abs(signed)),
        signed_b: Enum.map([from, toward], &CardRelationings.point(&1, "B"))
      }
    end

    circuit = ProjectioningManifold.crossing_regard(sources["projectioning-crossing"], "A")

    %{
      binding: %{
        scope: "Regarding only",
        source: "lawful-relationings.json#/squares",
        squares: squares,
        ground: ground,
        table: table,
        installed: circuit.installed_crossing,
        circuit: circuit.circuit,
        legs: circuit.legs,
        halves: circuit.diagonals
      },
      outward: measure.(s, w),
      returning: measure.(w, s),
      triangle: [p, d, c],
      limbs: [norm(sub(d, p)), norm(sub(c, p))],
      sacral_axis: [floor, p],
      post: sources["rail"].origin,
      light: sources["projectioning-light"].origin,
      eye: s,
      issuing: w,
      civic: sources["cob"].origin,
      screen_residual: norm(sub(screen.center, w)),
      point_course:
        ([{"seated TWO", s}, {"Table", table}, {"ZERO", ground}, {"sacral", p}] ++
           Enum.map(squares, &{&1.id, &1.center}) ++
           Enum.map(Enum.sort(sources), fn {id, t} -> {id, t.origin} end))
        |> Enum.reject(fn {_, point} -> norm(sub(point, w)) < 1.0e-9 end)
        |> Enum.map(fn {id, point} ->
          end_point = add(w, scale(unit(sub(point, w)), 6))

          %{
            name: id,
            a: point,
            b: CardRelationings.point(point, "B"),
            extent: norm(sub(point, w)),
            tip: end_point
          }
        end)
    }
  end

  def scissoring do
    base = ResponsiveApproach.initial()
    room = ResponsiveApproach.rooming_section(base)

    for {tilt, step} <- [{0, 0}, {45, 0}, {90, 0}, {0, 0}, {0, -1}, {0, 1}] do
      state = ResponsiveApproach.command(base, "tip-table", %{"delta" => tilt - base.table_tilt})
      t = ResponsiveApproach.table_section(state, room)
      wall = FurnishingSurface.geometry(step)

      %{
        tilt: state.table_tilt,
        table: t.path,
        axis: t.axis,
        pivot: t.point,
        degrees: wall.pivot,
        lower: wall.pivot_lower,
        upper: wall.pivot_upper,
        seam: wall.seam
      }
    end
  end

  defp degrees(y, x), do: :math.atan2(y, x) * 180 / :math.pi()

  defp net(cob, pocket, sources) do
    [a, b, c, d] = cob.reference
    center = scale(add(a, c), 0.5)
    [u, v] = [unit(sub(b, a)), unit(sub(d, a))]

    %{"halfSpans" => [x, y]} =
      Enum.find(
        InauguralComingAboard.pockets(InauguralComingAboard.prepared()),
        &(&1["key"] == pocket)
      )

    corners =
      for {i, j} <- [{-x, -y}, {x, -y}, {x, y}, {-x, y}],
          do: add(center, add(scale(u, i), scale(v, j)))

    w = sources["projectioning-cross"].origin
    k = sources["cob"].origin

    %{
      from: w,
      toward: k,
      receiver: pocket,
      corners: corners,
      hit: ProjectioningManifold.incidence(corners, w, sub(k, w)),
      mounted: nil
    }
  end

  # Invoked only after the signed owner and finite Pocketing election.
  def bind(wall, cards, sources, holding) do
    tamp = SituatedCamera.tamping_reference(cards, sources, holding)

    acquired =
      with %{turn: %{"ship" => ^holding}, binding: %{turn: turn, pocket: pocket}} <-
             SameMaterialSource.read(cards),
           %{turn: ^turn, phase: %{}} = cob <- AtRestStorybooking.cob(cards, "A") do
        cob
        |> Map.take([:turn, :opening, :phase, :pin, :head, :tail, :reference, :yt_toward_yt])
        |> Map.put(:net, net(cob, pocket, sources))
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
      seating: seated(sources),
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
