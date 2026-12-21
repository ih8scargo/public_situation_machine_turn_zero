defmodule PublicSituationMachineTurnZero.Architecture.AtRestRecursive do
  @moduledoc "Source-bound Diorama and prospective recursive framing in the ordinary Machine."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestWall,
    AtRestBodilySection,
    AtRestEmbodying,
    AtRestFootings,
    AtRestHarbor,
    AtRestMacaroni,
    AtRestOnOn,
    AtRestPlanes,
    AtRestOutreading,
    AtRestSeatBack,
    AtRestSuccessor,
    AtRestStringing,
    FurnishingSurface,
    AtRestTableGauge,
    CardRelationings,
    CardMotor,
    ConjointRegard,
    HelicalNext,
    CardThreshold,
    ClaspedPassage,
    Computatorium,
    NinthPerch,
    ProjectioningManifold,
    RetainedFifth,
    SeventhReference,
    TraversalingPurchase
  }

  @revision "9360fd15bc0135c83901158243a61214cac502fc"
  @corner_offices ["TOWARD Folder", "Succeeding FROM", "TOWARD File File", "Inherited FROM"]

  def read(cards, sources, holding) do
    world = Computatorium.native_world()
    reference = ProjectioningManifold.reliable()
    table = Computatorium.registration().optics
    perch = NinthPerch.read()
    course = held_course(cards, holding)
    instrument = AtRestOnOn.instrument(sources)
    material = AtRestStringing.read(cards, sources, holding)

    %{
      source: @revision,
      atlas: atlas(sources, cards),
      volumes: Map.take(world, ~w(six eight)),
      four: reference["here"],
      transverse: reference["seam"],
      working_seam: Computatorium.reference().seam,
      table: table,
      body: paths(sources, ~w(seated-human seat-cushion un-vanishing)),
      voicing: hd(CardThreshold.source()["paths"]["c-voice"]),
      divisions: divisions(world["eight"], table.finished_table),
      ninth: [perch.origin, perch.eighth_reference],
      five: sources["reciprocal-five"].registration.reciprocal_five,
      purchasing: AtRestTableGauge.flats(),
      seventh: SeventhReference.registered_zero(cards),
      gauge: AtRestTableGauge.gauge(),
      table_marks: AtRestTableGauge.table_marks(),
      corners: corners(reference["here"]["corners"]),
      chronology: chronology(course),
      coiling: AtRestFootings.read(cards),
      on_on: Map.put(instrument, :station, AtRestOnOn.initial_station(cards)),
      successor: AtRestSuccessor.read(cards, holding),
      material: material,
      draft_occasion: FurnishingSurface.ordinary_occasion(cards),
      seat_back: AtRestSeatBack.read(cards, sources),
      infrastructure: infrastructure(cards, sources, world, instrument, material, course)
    }
  end

  # The original Appliance scene remains the geometric authority. The atlas
  # indexes that scene and adds signed, read-only connections from the Card
  # and optical readers. No second owner is constructed from a chart.
  def atlas(sources, owner_cards \\ nil) do
    medium = TraversalingPurchase.medium()
    [sail] = medium["machinePiece"]["fittings"]["sail"]
    screen = ProjectioningManifold.reliable()["monitor"]
    helix = HelicalNext.reference()

    bearings =
      for d <- ConjointRegard.doors() do
        request = %{"door" => d.id, "index" => d.index, "source" => d.source, "extent" => ""}
        # Prepared geometry only. The acquired comparison stays in NINTH.
        camera = ConjointRegard.attach(%{chart: "A"}, request, %{}, helix).conjoint.camera

        Map.merge(
          d,
          Map.take(camera, [:yaw, :from, :first, :threshold, :face, :opening, :prepared])
        )
      end

    cards = card_intervals()

    seating = AtRestWall.seated(sources)
    seal = ground_section(seating)
    sweep = sweep(medium, sources)
    tamp = tamping(sources, seating.excursion)

    %{
      sweep: sweep,
      planes: AtRestPlanes.read(owner_cards, NinthPerch.read()),
      outreading: AtRestOutreading.read(helix),
      embodying: AtRestEmbodying.read(owner_cards, medium),
      seating: seating,
      seal: seal,
      tamping: tamp,
      macaroni:
        AtRestMacaroni.read(
          owner_cards,
          sweep,
          seating,
          tamp,
          sources["projectioning-crossing"].registration["corners"]
        ),
      gauge_return: gauge_return(),
      pairs: seat_pairs(seating.eye, helix),
      circles: circle_trials(seating, seal, screen),
      scissors: AtRestWall.scissoring(),
      screen: screen["corners"],
      center: screen["center"],
      seat: medium["seat"],
      cup: medium["soundCup"],
      sacral: medium["sacral"],
      cloth: Enum.take(sail, 4),
      bearings: bearings,
      cards: cards,
      pivot: FurnishingSurface.geometry(0).pivot_lower,
      hinge: sources["working-seam"].origin,
      public_sources:
        Map.new(sources, fn {id, t} ->
          {id, %{source: t.source, a: t.origin, b: reciprocal(t.origin)}}
        end)
    }
  end

  @doc "The existing ten Card rails. One unit per Card, independent of winding and TURN."
  def card_intervals do
    alias PublicSituationMachineTurnZero.Architecture.{EncompassingCards, VolumetricStanding}
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

    [[left, bottom, _], [right, top, _]] =
      Computatorium.native_world()["stock"]["cb:table"]["bounds"]

    [x, middle, z] = Computatorium.registration().optics.structural_table
    bore = VolumetricStanding.registration()["axial"]["boreRadius"]
    # CoBuilding uses G.pipe/4 with 16 sides. Its inscribed circle suffices
    # for a positive stock witness. Never infer clearance outside that circle.
    apothem = (right - left) / 2 * :math.cos(:math.pi() / 16)
    [_, here, _] = ProjectioningManifold.reliable()["here"]["center"]

    cuts = [
      {"Reliable HERE", here},
      {"Table underside", bottom},
      {"Structural THREE", middle},
      {"Finished Table", top}
    ]

    for %{ordinal: n, title: title} <- EncompassingCards.index() do
      [native | rails] = CardMotor.face(n, "A")["paths"]
      section = Enum.take(rails, 4)

      contacts =
        for stock <- ["cb:seat", "cb:table"],
            bounds = Computatorium.native_world()["stock"][stock]["bounds"],
            contact = profile_span(native, section, n, bounds, stock, bore, apothem),
            not is_nil(contact),
            do: contact

      stations =
        for {label, height} <- cuts,
            {[a = [_, y, _], b = [_, yy, _]], i} <-
              Enum.with_index(Enum.chunk_every(native, 2, 1, :discard)),
            y <= height and height < yy do
          t = (height - y) / (yy - y)

          %{
            label: label,
            at: n + (i + t) / (length(native) - 1),
            point: V.add(a, V.scale(V.sub(b, a), t))
          }
        end

      # Bound the complete clipped chord, including its interior, against
      # both cylinders. Retain each original sample inside the stock.
      spans =
        for {[a, b], i} <- Enum.with_index(Enum.chunk_every(native, 2, 1, :discard)),
            delta = V.sub(b, a),
            {lo, hi} <- [
              stock_interval(a, delta, [
                [left, bottom, z - (right - left) / 2],
                [right, top, z + (right - left) / 2]
              ])
            ],
            hi > lo do
          radial = fn t ->
            [u, _, v] = V.add(a, V.scale(delta, t))
            [u - x, 0, v - z]
          end

          p = radial.(lo)
          q = radial.(hi)
          d = V.sub(q, p)
          f = if V.dot(d, d) > 0, do: min(1, max(0, -V.dot(p, d) / V.dot(d, d))), else: 0
          inner = V.norm(V.add(p, V.scale(d, f))) - bore
          outer = apothem - max(V.norm(p), V.norm(q))

          %{
            bounds: Enum.map([lo, hi], &(n + (i + &1) / (length(native) - 1))),
            bore_margin: inner,
            rim_margin: outer,
            stock: inner > 0 and outer > 0
          }
        end

      Map.new(~w(A B), fn side ->
        face = CardMotor.face(n, side)
        path = hd(face[if(side == "A", do: "paths", else: "across")])

        world = Enum.map(path, &CardRelationings.native_point(&1, side))
        residual = Enum.zip_with(world, native, &V.norm(V.sub(&1, &2))) |> Enum.max()

        {side,
         %{
           id: face["id"],
           title: face["title"],
           path: path,
           world: world,
           interval: %{
             bounds: [n, n + 1],
             thing: title,
             office: face["office"],
             source: face["source"],
             offset: V.sub(List.last(path), hd(path)),
             inverse: residual,
             cuts:
               Enum.map(stations, fn c -> %{c | point: CardRelationings.point(c.point, side)} end),
             spans: spans,
             profile: face["profile"],
             contacts:
               Enum.map(contacts, fn c ->
                 %{c | limits: Enum.map(c.limits, &CardRelationings.point(&1, side))}
               end),
             passage: nil,
             support: nil
           }
         }}
      end)
    end
  end

  @doc "Read the prepared profile's stock contacts in Card order in the selected chart."
  def prepared_stock_contacts(chart) when chart in ~w(A B) do
    Enum.flat_map(card_intervals(), & &1[chart].interval.contacts)
  end

  # Clip the full constant section against the slab in the native frame.
  # The limiting points need not lie on the centerline. Certify the complete
  # radial envelope before reporting the vertical span as stock contact.
  defp profile_span(path, rails, n, [[xl, yl, zl], [xh, yh, zh]], stock, bore, apothem) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    origin = hd(path)
    [_, dy, _] = step = V.sub(List.last(path), origin)
    corners = Enum.map(rails, &hd/1)
    [_, y0, _] = low = Enum.min_by(corners, &Enum.at(&1, 1))
    [_, y1, _] = high = Enum.max_by(corners, &Enum.at(&1, 1))
    lo = max(0, (yl - y1) / dy)
    hi = min(1, (yh - y0) / dy)
    at = fn p, t -> V.add(p, V.scale(step, t)) end

    linear = fn rail ->
      Enum.with_index(rail)
      |> Enum.all?(fn {p, i} ->
        V.norm(V.sub(p, at.(hd(rail), i / (length(path) - 1)))) < 1.0e-10
      end)
    end

    if lo <= hi and Enum.all?([path | rails], linear) do
      envelope = for t <- [lo, hi], p <- corners, do: at.(p, t)
      {xmin, xmax} = Enum.min_max(Enum.map(envelope, &hd/1))
      {zmin, zmax} = Enum.min_max(Enum.map(envelope, &List.last/1))
      x = (xl + xh) / 2
      z = (zl + zh) / 2
      dx = max(0, max(xmin - x, x - xmax))
      dz = max(0, max(zmin - z, z - zmax))

      inside =
        case stock do
          "cb:seat" ->
            xmin >= xl and xmax <= xh and zmin >= zl and zmax <= zh

          "cb:table" ->
            dx * dx + dz * dz > bore * bore and
              Enum.all?(envelope, fn [u, _, v] ->
                (u - x) * (u - x) + (v - z) * (v - z) < apothem * apothem
              end)
        end

      if inside do
        %{
          stock: stock,
          bounds: [n + lo, n + hi],
          limits: [at.(if(y1 > yh, do: low, else: high), lo), at.(low, hi)],
          begins_inside: y1 > yl and y0 < yh,
          top_face_gap_at_entry: y0 + dy * lo - yh,
          permitted_bearing: nil
        }
      end
    end
  end

  # All stock clipping is in the native frame. Map the resulting points,
  # never a pair of opposite bounding-box corners, into the reciprocal chart.
  # Read the Landinging rim and reproduce HeadTailRegistration.circle/0
  # from its own sacral, transverse and Monitor operands. These are comparison
  # drawings only. No receiver identity, stock offset or Motor event is created.
  defp circle_trials(seating, seal, screen) do
    alias PublicSituationMachineTurnZero.Architecture.{CivicInstrument, EmbodiedRegarding}
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    paths = CardRelationings.source()["frozen"]["groundward-foundations"]["paths"]
    [[g]] = paths["groundward-zero"]
    rim = Enum.concat(paths["landinging"])

    ground = %{
      center: g,
      radius: V.norm(V.sub(hd(rim), g)),
      rim: rim,
      source: "groundward-foundations · Landinging"
    }

    [left, right] = Computatorium.reference().seam
    normal = CivicInstrument.source()["registration"]["monitor"]["normal"]
    root = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["sacral"]
    mid = V.scale(V.add(left, right), 0.5)
    axis = V.unit(V.sub(right, left))
    up = Computatorium.axes().up
    center = V.add(root, V.scale(normal, V.dot(V.sub(mid, root), normal)))
    radius = V.norm(V.sub(right, left)) / 2

    arc =
      for i <- 0..64 do
        angle = i * :math.pi() / 32

        V.add(
          center,
          V.add(V.scale(axis, radius * :math.cos(angle)), V.scale(up, radius * :math.sin(angle)))
        )
      end

    head = %{center: center, radius: radius, rim: arc, source: "Head–Tail · transverse Bar"}
    projected = Enum.find(seating.binding.squares, &(&1.id == "monitor-FOUR-projected-HERE"))
    down = {seating.issuing, seating.ground_course["A"].sacral}
    across = {seating.eye, seating.issuing}

    for {label, square, circle, ray} <- [
          {"Grounded HERE", seal.purchases.a, ground, down},
          {"Closure SIX", seal.closure, ground, down},
          {"World SIX", seal.world, ground, down},
          {"Reliable Monitor FOUR", screen["corners"], head, across},
          {"Projected HERE FOUR", projected.placed, head, across}
        ] do
      %{
        label: label,
        source: circle.source,
        radius: circle.radius,
        rim: circle.rim,
        a: compare_square(square, circle, ray, "A"),
        b: compare_square(square, circle, ray, "B")
      }
    end
  end

  defp compare_square(square, circle, {start, finish}, chart) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    map = &CardRelationings.point(&1, chart)
    [a, b, c, d] = original = Enum.map(square, map)
    fixed = map.(circle.center)
    center = V.scale(V.add(a, c), 0.5)
    delta = V.sub(fixed, center)
    inverse = V.sub(center, fixed)
    trial = Enum.map(original, &V.add(&1, delta))
    from = map.(start)
    toward = map.(finish)

    read = fn corners ->
      h = receiver(from, toward, {:square, corners})
      [o, x, _, y] = corners

      margins =
        for edge <- [x, y] do
          v = V.sub(edge, o)
          half = V.norm(v) / 2
          half - abs(V.dot(V.sub(fixed, o), V.unit(v)) - half) - circle.radius
        end

      Map.put(h, :rim_margin, Enum.min(margins))
    end

    %{
      center: center,
      fixed: fixed,
      delta: delta,
      inverse: inverse,
      normal: V.unit(V.cross(V.sub(b, a), V.sub(d, a))),
      ray: [from, toward],
      before: read.(original),
      comparison: read.(trial),
      restored: Enum.map(trial, &V.add(&1, inverse))
    }
  end

  defp ground_section(seating) do
    alias PublicSituationMachineTurnZero.Architecture.ClosingFraming
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    stock = AtRestAxleSection.read()
    here = Enum.find(seating.binding.squares, &(&1.id == "grounded-HERE"))
    ground = seating.ground_course["A"]
    closure = hd(ClosingFraming.offices()).a.corners
    [[x0, y, z0], [x1, _, z1]] = Computatorium.native_world()["six"]
    world = [[x0, y, z1], [x1, y, z1], [x1, y, z0], [x0, y, z0]]
    c = ProjectioningManifold.reliable()["monitor"]["center"]
    p = ground.sacral

    courses = [
      {"W → P", seating.issuing, p},
      {"C → P", c, p},
      {"P → C", p, c},
      {"P → F", p, ground.foot}
    ]

    trials =
      for {name, start, through} <- courses do
        hit = ProjectioningManifold.incidence(here.placed, start, V.sub(through, start))
        [x, _, z] = hit.point

        margins =
          for {key, points} <- [here: here.placed, closure: closure, world: world], into: %{} do
            {l, r} = Enum.min_max(Enum.map(points, &hd/1))
            {b, t} = Enum.min_max(Enum.map(points, &List.last/1))
            {key, Enum.min([x - l, r - x, z - b, t - z])}
          end

        encounters =
          for {box, index} <- Enum.with_index(stock.floor),
              hit.parameter >= 0,
              segment = clip_stock(start, hit.point, box),
              segment != nil do
            %{index: index, a: segment, b: Enum.map(segment, &reciprocal/1)}
          end

        path = [start, through, hit.point]

        %{
          name: name,
          a: path,
          b: Enum.map(path, &reciprocal/1),
          parameter: hit.parameter,
          margins: margins,
          disk:
            (x1 - x0) / 2 -
              :math.sqrt(:math.pow(x - (x0 + x1) / 2, 2) + :math.pow(z - (z0 + z1) / 2, 2)),
          encounters: encounters
        }
      end

    [r0, r1, r2, _] = supports = Computatorium.table_support_marks()
    [rear, front] = Enum.at(stock.floor, 2)
    [axle, _] = stock.axle

    %{
      supports: %{
        a: supports,
        b: Enum.map(supports, &reciprocal/1),
        edge: V.norm(V.sub(r1, r0)),
        diagonal: V.norm(V.sub(r2, r0))
      },
      foot_offsets: %{
        rear: List.last(rear) - List.last(ground.foot),
        bore: List.last(front) - List.last(ground.foot),
        axle: List.last(axle) - List.last(ground.foot)
      },
      purchases: %{a: here.placed, b: Enum.map(here.placed, &reciprocal/1)},
      upper: %{extent: [8, 4], corners: nil, stock: nil, attachment: nil},
      closure: closure,
      world: world,
      trials: trials,
      stock: Map.take(stock, [:source, :floor, :axle]),
      clearance: (stock.bore - stock.width) / 2
    }
  end

  # Keep the placed ordinal. In particular, prepared station zero starts on
  # the second winding, not on the first point with the same plan address.
  @coil_path "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @coil_file Path.expand("../../../" <> @coil_path, __DIR__)
  @external_resource @coil_file
  @placed_coil @coil_file |> File.read!() |> Jason.decode!() |> get_in(["assembly", "coil"])

  defp seat_pairs(eye, helix) do
    [0, stride] = helix.courses.spatial.winding
    stock = Computatorium.native_world()["stock"]["cb:seat"]
    bounds = stock["bounds"]

    rows =
      @placed_coil
      |> Enum.zip(Enum.drop(@placed_coil, stride))
      |> Enum.with_index(fn {upper, lower}, i ->
        %{
          upper: seat_course(i, eye, upper, bounds),
          lower: seat_course(i + stride, eye, lower, bounds)
        }
      end)

    groups =
      rows
      |> Enum.chunk_by(&{&1.upper.hit, &1.lower.hit})
      |> Enum.map(fn [first | _] = group ->
        %{
          first: first.upper.index,
          last: List.last(group).upper.index,
          count: length(group),
          upper: first.upper.hit,
          lower: first.lower.hit
        }
      end)

    %{
      eye: %{a: eye, b: reciprocal(eye)},
      bounds: bounds,
      revision: stock["revision"],
      source: @coil_path <> "#/assembly/coil",
      stride: stride,
      rows: rows,
      groups: groups,
      prepared_zero: hd(helix.stations).sample
    }
  end

  defp seat_course(index, eye, point, bounds) do
    forward = seat_cut(eye, point, bounds)

    %{
      index: index,
      a: point,
      b: reciprocal(point),
      hit: not is_nil(forward),
      forward: forward,
      reverse: seat_cut(point, eye, bounds)
    }
  end

  # Use the registered producer for both poses. Neither chart nor station
  # changes the elected plane or installs a Bar on its boundary.
  defp tamping(sources, excursion) do
    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestWedgingNeedle,
      ReciprocalRegistration
    }

    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    initial = ReciprocalRegistration.initial()
    bow = ReciprocalRegistration.read(initial).bow
    wedge = AtRestWedgingNeedle.wedge()
    optics = AtRestOnOn.instrument(sources)

    cut = fn frame, ray ->
      ProjectioningManifold.incidence(Enum.take(frame.boundary, 4), ray.origin, ray.direction)
    end

    [a, b] = excursion.seam
    axis = V.unit(V.sub(b, a))

    planes =
      for {key, id} <- [ground: "grounded-HERE", inclined: "constitutional:HERE"], into: %{} do
        origin = ReciprocalRegistration.command(initial, "plane", %{"plane" => id})
        square = ReciprocalRegistration.read(origin).tamping

        tamp =
          origin
          |> ReciprocalRegistration.command("pose", %{"pose" => "tamp"})
          |> ReciprocalRegistration.read()
          |> Map.fetch!(:tamping)

        delta = V.sub(tamp.where, square.where)

        returned =
          Enum.zip_with(square.boundary, tamp.boundary, fn p, q ->
            V.norm(V.sub(p, V.sub(q, delta)))
          end)

        charts =
          for side <- ~w(A B), into: %{} do
            from = CardRelationings.point(square.where, side)
            to = CardRelationings.point(tamp.where, side)
            {side, %{from: from, to: to, delta: V.sub(to, from)}}
          end

        {key,
         %{
           source: id,
           eye: [cut.(square, optics.eye), cut.(tamp, optics.eye)],
           light: [cut.(square, optics.light), cut.(tamp, optics.light)],
           square: square,
           out: tamp,
           charts: charts,
           extent: V.norm(delta),
           inverse_error: Enum.max(returned),
           along: V.dot(delta, axis),
           residuals:
             for(
               pose <- excursion.wall,
               do:
                 Enum.map(pose.registration.slide, fn shift ->
                   V.norm(V.sub(delta, V.scale(axis, shift)))
                 end)
             )
         }}
      end

    %{
      planes: planes,
      bow: bow,
      wedging: wedge,
      slate: CardThreshold.source()["slate"]["native"] |> hd() |> Enum.take(4),
      cage: Enum.take(hd(sources["letter-cage"].shapes).points, 4),
      endpoint_binding: nil,
      bar_joint: nil,
      width: nil,
      window: nil,
      arrival: nil
    }
  end

  defp gauge_return do
    %{section: [there, two], stock: stock, office: office} = AtRestTableGauge.gauge()

    %{
      office: office,
      stock: stock["id"],
      revision: stock["revision"],
      forward: seat_cut(there, two, stock["bounds"]),
      reverse: seat_cut(two, there, stock["bounds"])
    }
  end

  defp seat_cut(start, finish, [low, high] = bounds) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    delta = V.sub(finish, start)

    if interval = stock_interval(start, delta, bounds) do
      for t <- Tuple.to_list(interval) do
        point = V.add(start, V.scale(delta, t))

        faces =
          for {p, l, h, axis} <- Enum.zip([point, low, high, ~w(X Y Z)]),
              {edge, sign} <- [{l, "−"}, {h, "+"}],
              abs(p - edge) < 1.0e-9,
              do: sign <> axis

        %{t: t, faces: faces, a: point, b: reciprocal(point)}
      end
    end
  end

  defp clip_stock(start, finish, bounds) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    delta = V.sub(finish, start)

    if interval = stock_interval(start, delta, bounds) do
      for t <- Tuple.to_list(interval), do: V.add(start, V.scale(delta, t))
    end
  end

  defp stock_interval(start, delta, [low, high]) do
    Enum.zip([start, delta, low, high])
    |> Enum.reduce_while({0.0, 1.0}, fn {s, d, l, h}, {a, b} ->
      cond do
        abs(d) < 1.0e-12 and (s < l or s > h) ->
          {:halt, nil}

        abs(d) < 1.0e-12 ->
          {:cont, {a, b}}

        true ->
          {u, v} = Enum.min_max([(l - s) / d, (h - s) / d])
          if max(a, u) > min(b, v), do: {:halt, nil}, else: {:cont, {max(a, u), min(b, v)}}
      end
    end)
  end

  defp bellows_trials(frame, s, w) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

    for chart <- ~w(A B), into: %{} do
      place = &CardRelationings.point(&1, chart)
      [a, b] = Enum.map([s, w], place)
      [o, x, _, y] = corners = Enum.map(Enum.take(frame["opening"], 4), place)
      normal = V.unit(V.cross(V.sub(x, o), V.sub(y, o)))
      direction = V.sub(b, a)
      forward = ProjectioningManifold.incidence(corners, a, direction)

      margins =
        Enum.zip_with(forward.uv, [x, y], fn fraction, edge ->
          min(fraction, 1 - fraction) * V.norm(V.sub(edge, o))
        end)

      signed = V.dot(direction, normal)
      transverse = V.norm(V.sub(direction, V.scale(normal, signed)))

      {chart,
       %{
         from: a,
         toward: b,
         delta: direction,
         extent: V.norm(direction),
         angle: :math.atan2(signed, transverse) * 180 / :math.pi(),
         corners: corners,
         forward: forward,
         margins: margins,
         reverse: ProjectioningManifold.incidence(corners, b, V.sub(a, b)),
         bump: nil
       }}
    end
  end

  # Two placements of the filed Table. Re-evaluate each pose from the
  # original rim so neither a chart change nor a reverse step adds drift.
  # Clip in the common native frame. Each receiving edge and S define one
  # half-space. The depth cut excludes extensions past the source Opening.
  defp edges([]), do: []
  defp edges([head | tail] = points), do: Enum.zip(points, tail ++ [head])

  defp cut_face(points, distance) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

    Enum.flat_map(edges(points), fn {a, b} ->
      u = distance.(a)
      v = distance.(b)
      kept = if u >= 0, do: [a], else: []

      if u >= 0 != v >= 0 do
        kept ++ [V.add(a, V.scale(V.sub(b, a), u / (u - v)))]
      else
        kept
      end
    end)
  end

  defp common_patch(eye, opening, faces) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

    points =
      Enum.reduce(faces, opening, fn {_, [first, _, opposite, _] = face}, polygon ->
        middle = V.scale(V.add(first, opposite), 0.5)
        depth = List.last(first)
        forward = cut_face(polygon, fn p -> List.last(p) - depth end)

        Enum.reduce(edges(face), forward, fn {a, b}, prior ->
          n = V.cross(V.sub(a, eye), V.sub(b, eye))
          sign = if V.dot(n, V.sub(middle, eye)) > 0, do: 1, else: -1
          cut_face(prior, fn p -> sign * V.dot(n, V.sub(p, eye)) end)
        end)
      end)

    twice = Enum.reduce(edges(points), [0, 0, 0], fn {a, b}, v -> V.add(v, V.cross(a, b)) end)
    %{vertices: points, area: V.norm(twice) / 2}
  end

  defp gallery_faces(monitor) do
    paths = CardThreshold.source()["paths"]

    [[left, low, front], [right, high, back]] =
      Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]

    stock = fn z -> [[left, low, z], [right, low, z], [right, high, z], [left, high, z]] end
    square = CardRelationings.source()["frozen"]["regarding"]["paths"]["square"]

    [
      square: Enum.take(hd(square), 4),
      slate: Enum.take(hd(paths["c-slate"]), 4),
      pane_near: Enum.take(hd(paths["c-pane-near"]), 4),
      pane_far: Enum.take(hd(paths["c-pane-far"]), 4),
      stock_near: stock.(front),
      four: monitor,
      stock_far: stock.(back)
    ]
  end

  defp receiver(eye, center, {name, [a, b, _, d] = corners}) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    hit = ProjectioningManifold.incidence(corners, eye, V.sub(center, eye))
    reverse = ProjectioningManifold.incidence(corners, center, V.sub(eye, center))
    margins = Enum.zip_with(hit.uv, [b, d], fn f, p -> min(f, 1 - f) * V.norm(V.sub(p, a)) end)

    state =
      cond do
        hit.parameter < 0 -> "behind"
        hit.parameter > 1 -> "beyond"
        Enum.min(margins) < -1.0e-9 -> "outside"
        true -> "inside"
      end

    %{
      name: name,
      corners: corners,
      forward: hit,
      reverse: reverse,
      margins: margins,
      state: state
    }
  end

  # The last vertex closes the filed polygon. It is not a fifth corner.
  defp course(eye, center, opening, faces) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    layers = Enum.map(faces, &receiver(eye, center, &1))
    four = Enum.find(layers, &(&1.name == :four))
    [a, b, _, d] = monitor = four.corners
    delta = V.sub(center, eye)
    normal = V.unit(V.cross(V.sub(b, a), V.sub(d, a)))
    foot = V.add(eye, V.scale(normal, V.dot(V.sub(a, eye), normal)))

    %{
      layers: layers,
      eye: eye,
      center: center,
      foot: foot,
      monitor: monitor,
      distance: V.norm(delta),
      forward: four.forward,
      reverse: four.reverse,
      margins: four.margins,
      state: four.state,
      door: ProjectioningManifold.incidence(opening, eye, delta),
      returning: ProjectioningManifold.incidence(opening, center, V.sub(eye, center))
    }
  end

  defp sweep(medium, sources) do
    alias PublicSituationMachineTurnZero.Architecture.{ResponsiveApproach, CivicInstrument}
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    piece = medium["machinePiece"]
    fixed = piece["fixed"]
    civic = CivicInstrument.source()
    table = ResponsiveApproach.source()["table"]
    f = table["point"]
    seat = medium["seat"]
    w = sources["projectioning-cross"].origin
    s = sources["regarding-eye"].origin
    base = ResponsiveApproach.initial()

    poses =
      for {center, tilt} <- [{f, 0}, {f, 45}, {f, 90}, {seat, 90}, {seat, 45}, {seat, 0}] do
        state =
          ResponsiveApproach.command(base, "tip-table", %{"delta" => tilt - base.table_tilt})

        room = %{table_point: center, table: hd(table["paths"])}
        rims = ResponsiveApproach.table_boundaries(state, room)
        axis = ResponsiveApproach.table_section(state, nil).axis
        paths = [rims.upper.outer, rims.upper.inner, rims.lower.outer, rims.lower.inner]

        %{
          center: center,
          tilt: tilt,
          rims: paths,
          axis: axis,
          source: rims.source,
          a: V.sub(center, f),
          b: V.sub(reciprocal(center), reciprocal(f)),
          sample: Enum.at(hd(paths), 24),
          sample_b: reciprocal(Enum.at(hd(paths), 24))
        }
      end

    monitor = ProjectioningManifold.reliable()["monitor"]["corners"]

    faces = gallery_faces(monitor)
    faces_b = Enum.map(faces, fn {name, corners} -> {name, Enum.map(corners, &reciprocal/1)} end)

    wedges =
      for wedge <- civic["wedgings"] do
        [left, _, right | _] = wedge["opening"]
        center = V.scale(V.add(left, right), 0.5)
        [x, _, z] = offset = V.sub(center, w)

        %{
          id: wedge["id"],
          patch: common_patch(s, Enum.take(wedge["opening"], 4), faces),
          courses: %{
            a: course(s, center, Enum.take(wedge["opening"], 4), faces),
            b:
              course(
                reciprocal(s),
                reciprocal(center),
                Enum.map(Enum.take(wedge["opening"], 4), &reciprocal/1),
                faces_b
              )
          },
          floor: wedge["floor"],
          opening: wedge["opening"],
          center: center,
          a: offset,
          b: V.sub(reciprocal(center), reciprocal(w)),
          azimuth: :math.atan2(x, -z) * 180 / :math.pi()
        }
      end

    sections =
      for frame <- CardThreshold.source()["bellows"] do
        hit = fn key ->
          ProjectioningManifold.incidence(Enum.take(frame[key], 4), s, V.sub(w, s))
        end

        p = frame["reference"]

        %{
          index: frame["index"],
          angle: frame["angle"],
          section: frame["section"],
          opening: frame["opening"],
          basis: frame["basis"],
          a: p,
          b: reciprocal(p),
          reciprocal_trials: bellows_trials(frame, s, w),
          section_hit: hit.("section"),
          opening_hit: hit.("opening"),
          offsets:
            Enum.map(poses, fn pose ->
              %{a: V.sub(p, pose.center), b: V.sub(reciprocal(p), reciprocal(pose.center))}
            end)
        }
      end

    %{
      piece: Map.take(piece, ~w(id lower upper)),
      stock: Map.take(fixed, ~w(seat axle landinging)),
      tube: hd(civic["card"]["paths"]),
      poses: poses,
      wedges: wedges,
      sections: sections,
      cylinder: ResponsiveApproach.source()["cylinder"]["points"],
      coupling: nil
    }
  end

  defp corners(points) do
    Enum.zip_with(
      [points, @corner_offices, ~w(lower-left lower-right upper-right upper-left)],
      fn [point, office, location] ->
        %{location: location, office: office, a: point, b: reciprocal(point)}
      end
    )
  end

  defp divisions([[left, _, lo], [right, _, hi]], [x, y, z]) do
    for i <- 0..4 do
      at = lo + i * (hi - lo) / 4
      point = [x, y, at]

      %{
        z: at,
        offset: at - z,
        a: point,
        b: reciprocal(point),
        horizon: [[left, y, at], [right, y, at]]
      }
    end
  end

  defp held_course(cards, holding) when is_binary(holding) do
    case TraversalingPurchase.course(cards) do
      %{"ship" => ^holding} = course -> course
      _ -> nil
    end
  end

  defp held_course(_, _), do: nil

  defp chronology(course) do
    for turn <- (course && course["turns"]) || [],
        turn["ship"] == course["ship"],
        is_integer(turn["index"]),
        point = turn["projectedFooting"] || get_in(turn, ["plane", "center"]),
        match?([_, _, _], point) do
      %{
        turn: turn["index"],
        point: point,
        reciprocal_point: reciprocal(point),
        point_office: if(turn["projectedFooting"], do: "projected Footing", else: "plane center"),
        revision: turn["revision"] || turn["ordinaryRevision"],
        material: turn["material"],
        predecessor: turn["preceding"],
        source: turn["pocket"] || turn["source"] || turn["aperture"]
      }
    end
    |> Enum.sort_by(& &1.turn)
  end

  defp infrastructure(cards, sources, world, instrument, material, course) do
    turn = TraversalingPurchase.current(course)
    wall = AtRestHarbor.issuing_reference(sources, "A")

    retained =
      if turn && turn["ship"] == course["ship"], do: RetainedFifth.read(cards, turn, "A")

    center = ClaspedPassage.frame(nil)["center"]

    %{
      fixed_optics: %{
        eye: Map.take(instrument.eye, [:source, :hit]),
        light: Map.take(instrument.light, [:source, :hit]),
        mounted_width: nil,
        installed_screen_offset: nil
      },
      bar: Map.take(instrument.bar, [:id, :source, :endpoints]),
      piton: instrument.piton,
      prepared_pinning:
        AtRestBodilySection.pinning() |> Map.take([:half, :translated, :inverse_residual]),
      axle:
        Map.take(AtRestAxleSection.read(), [:source, :origin, :width, :bore, :axial_interval]),
      issuing:
        Map.take(wall, [:source, :wall, :prepared_route, :prepared_through, :fitted_contact]),
      head: get_in(material, [:section, :head, "source"]),
      retained_purchase:
        retained &&
          %{
            phase: retained.phase,
            opening: retained.purchase["opening"],
            established_at: retained.purchase["establishedAt"]
          },
      six_return: %{center: center, extent: 6, signed_endpoints: nil},
      groundward_to_ceiling: world["fixed"]["post"],
      tone_profile:
        cards
        |> AtRestOnOn.tone_reference()
        |> Map.take([:hz, :level])
        |> Map.put(:elected, is_map(cards["sounding_profile"]))
    }
  end

  defp paths(sources, addresses) do
    for address <- addresses, thing = sources[address], shape <- thing.shapes, do: shape.points
  end

  defp reciprocal(point), do: CardRelationings.point(point, "B")
end
