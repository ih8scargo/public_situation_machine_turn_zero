defmodule CR178Reciprocal do
  alias PublicSituationMachineTurnZero.Architecture.{
    ApplianceShell,
    AtRestConjoint,
    AtRestNativeIII,
    AtRestScene,
    AtRestTableGauge,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    CardThreshold,
    EncompassingCards,
    FurnishingSurface,
    HelicalNext,
    InscriptionResolution,
    PrimitiveRegistration,
    ProjectioningLaw,
    ProjectioningLawU13,
    ProjectioningManifold,
    SeamContacts,
    SeventhReference,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @tolerance 1.0e-10
  @reciprocal [[1, 0, 0], [0, -1, 0], [0, 0, -1]]

  def run do
    {build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    build = String.trim(build)
    scene = AtRestScene.read()
    cards = CardMotor.initial()
    standing = %{holding: false, sequence: 0, turn: 0, elected_locality: nil}

    context = %{
      build: build,
      geometry_revision: scene.geometry_revision,
      standing: standing,
      cards: cards,
      shell: ApplianceShell.read(scene),
      things: Map.new(scene.things, &{&1.id, &1})
    }

    before = custody(cards)
    card_reads = card_walks(cards)
    equal!(custody(cards), before, "read-only starting custody")

    %{
      executable: build,
      geometry_revision: scene.geometry_revision,
      four_crossing: four_crossing(context),
      caging: caging(context),
      native_addresses: other_addresses(context),
      card_walks: card_reads,
      stationing: helical(),
      projectioning_law: law(context.things),
      workshop_projection: workshop_projection(context),
      seventh_zero: seventh(cards),
      initial_custody: before,
      road: road(cards)
    }
  end

  def json_value(value) when is_tuple(value), do: value |> Tuple.to_list() |> json_value()
  def json_value(value) when is_list(value), do: Enum.map(value, &json_value/1)

  def json_value(value) when is_map(value),
    do: Map.new(value, fn {key, item} -> {key, json_value(item)} end)

  def json_value(value), do: value

  defp equal!(actual, expected, label) do
    unless actual == expected, do: raise("#{inspect(label)} differs: #{inspect(actual)}")
    actual
  end

  defp close!(actual, expected, label) do
    unless norm(sub(actual, expected)) < @tolerance,
      do: raise("#{inspect(label)} differs: #{inspect(actual)} versus #{inspect(expected)}")

    actual
  end

  defp read(context, id, chart, extra \\ %{}) do
    query = %{
      "id" => id,
      "revision" => context.build,
      "chart" => chart,
      "geometry_revision" => context.geometry_revision
    }

    PrimitiveRegistration.read(Map.merge(query, extra), context)
  end

  defp pair(context, id, extra \\ %{}) do
    {:ok, a} = read(context, id, "A", extra)
    {:ok, b} = read(context, id, "B", extra)
    equal!(b.digest, a.digest, id)
    equal!(b.geometry, a.geometry, id)
    equal!(b.held_here, context.standing, id)
    equal!(a.held_here, context.standing, id)
    equal!(a.consequential.approved_by_this_read, false, id)
    equal!(b.consequential.approved_by_this_read, false, id)

    if signed = a.frame.va_vb do
      close!(a.frame.selected.origin, signed.origin.inverse, id)
      close!(b.frame.selected.origin, signed.origin.b, id)

      for {axis, inverse} <- Enum.zip(a.frame.selected.basis, signed.inverse_axes_to_a),
          do: close!(axis, inverse, id)
    end

    {a, b}
  end

  defp four_crossing(context) do
    crossing = Map.fetch!(context.things, "projectioning-crossing")

    for chart <- ~w(A B), into: %{} do
      registered = ProjectioningManifold.crossing_regard(crossing, chart)

      for {id, diagonal} <- registered.diagonals do
        close!([diagonal.chord], [4 * :math.sqrt(2)], {chart, id})

        for portion <- diagonal.halves,
            do: close!([portion.extent], [2 * :math.sqrt(2)], {chart, id, portion.office})
      end

      corners = Enum.take(registered.circuit, 4)

      for {entry, index} <- Enum.with_index(registered.entrances) do
        next = Enum.at(corners, rem(index + 1, 4))
        last = Enum.at(corners, rem(index + 3, 4))

        for neighbor <- [next, last] do
          edge = sub(neighbor, entry.from)
          cosine = dot(edge, entry.direction) / (norm(edge) * norm(entry.direction))
          close!([cosine], [:math.sqrt(0.5)], {chart, entry.corner})
        end

        close!(add(entry.from, entry.direction), registered.center, {chart, entry.corner})
      end

      {chart, Map.take(registered, [:source, :center, :diagonals, :entrances])}
    end
  end

  defp caging(context) do
    {eight, _} = pair(context, "G02")
    {six, _} = pair(context, "G03")
    cells = for id <- eight.geometry.ids, do: elem(pair(context, id), 0).geometry
    count = length(cells)
    equal!(count, 512, :cages)
    equal!(length(six.geometry.ids), 216, :six)

    for id <- six.geometry.ids do
      {row, _} = pair(context, id, %{"within" => "SIX"})
      equal!(row.family, "G03", id)
    end

    groups =
      cells
      |> Enum.flat_map(& &1["faces"])
      |> Enum.map(fn face ->
        {a, b} = pair(context, face["id"])
        equal!(a.geometry, face, face["id"])
        equal!(b.frame.selected.basis, face["basisB"], face["id"])
        face
      end)
      |> Enum.group_by(& &1["interface"])

    counts = Enum.frequencies_by(groups, fn {_, faces} -> length(faces) end)
    equal!(counts, %{1 => 384, 2 => 1344}, :interfaces)

    for {_id, [a, b]} <- groups, {from, toward} <- [{a, b}, {b, a}] do
      equal!(from["opposite"], toward["id"], from["id"])
      equal!(from["origin"], toward["origin"], from["id"])
      equal!(from["forward"], @reciprocal, from["id"])
      equal!(toward["inverse"], @reciprocal, toward["id"])
      [u, v, n] = from["basis"]
      equal!(cross(u, v), n, from["id"])
      equal!(toward["basis"], [u, scale(v, -1), scale(n, -1)], toward["id"])

      for chart <- ~w(A B) do
        regarded = &CardRelationings.point(&1, chart)
        origin = sub(from["origin"], scale(n, 0.5))
        destination = add(from["origin"], scale(n, 0.5))
        direction = sub(regarded.(destination), regarded.(origin))
        receiver = Enum.map(toward["corners"], regarded)
        exact = ProjectioningManifold.incidence(receiver, regarded.(origin), direction)
        close!([exact.parameter | exact.uv], [0.5, 0.5, 0.5], :finite_crossing)
        close!([exact.signed], [-1], :oncoming)
        equal!(exact.inside, true, :finite_crossing)

        swapped =
          ProjectioningManifold.incidence(Enum.reverse(receiver), regarded.(origin), direction)

        close!([swapped.signed], [1], :swapped_face)

        displaced =
          ProjectioningManifold.incidence(receiver, regarded.(add(origin, u)), direction)

        equal!(displaced.inside, false, :finite_displacement)
        stopped = sub(regarded.(add(origin, scale(n, 0.25))), regarded.(origin))
        early = ProjectioningManifold.incidence(receiver, regarded.(origin), stopped)
        close!([early.parameter], [2], :stopped_short)

        equal!(
          ProjectioningManifold.incidence(receiver, regarded.(origin), [0, 0, 0]),
          nil,
          :scrub
        )
      end

      for point <- from["corners"] ++ [add(from["origin"], scale(n, 0.125))] do
        local = CardThreshold.chart(point, from["origin"], from["basis"])
        reciprocal = Enum.map(from["forward"], &dot(&1, local))
        returned = Enum.map(toward["inverse"], &dot(&1, reciprocal))

        close!(
          CardThreshold.resolve(reciprocal, toward["origin"], toward["basis"]),
          point,
          from["id"]
        )

        close!(returned, local, from["id"])
      end
    end

    for {_id, [face]} <- groups do
      equal!(
        Map.take(face, ~w(opposite neighbor forward inverse)),
        %{"opposite" => nil, "neighbor" => nil, "forward" => nil, "inverse" => nil},
        face["id"]
      )
    end

    controls = [
      {"EIGHT/0/0/0", "A", %{"within" => "SIX"}, :outside_named_region},
      {"EIGHT/8/0/0", "A", %{}, :unregistered_cell_or_face},
      {"EIGHT/1/1/1/face/X/0", "A", %{}, :unregistered_cell_or_face},
      {"EIGHT/1/1/1", "C", %{}, :unregistered_chart},
      {"EIGHT/1/1/1", "A", %{"geometry_revision" => "stale"}, :stale_geometry_revision},
      {"EIGHT/1/1/1", "B", %{"revision" => "stale"}, :stale_revision}
    ]

    for {id, chart, extra, refusal} <- controls,
        do: equal!(read(context, id, chart, extra), {:error, refusal}, id)

    census = CageCensus.summary(cells)

    %{
      addresses: count,
      six: length(six.geometry.ids),
      directed_faces: census["localFaces"],
      interior_interfaces: counts[2],
      boundary_faces: counts[1],
      controls: Enum.map(controls, &elem(&1, 3)),
      open: census["missing"],
      example: groups["EIGHT/face/X/1/1/1"]
    }
  end

  defp other_addresses(context) do
    index = PrimitiveRegistration.index(context.build, context.geometry_revision)
    for id <- index.addresses, do: pair(context, id)
    {letters, _} = pair(context, "G07")
    {rail, _} = pair(context, "G06")

    ids =
      Enum.map(letters.geometry.cages, & &1["id"]) ++
        Enum.map(rail.geometry.rail, & &1.id) ++
        Enum.map(rail.geometry.stations, &("theatre-station/" <> &1["id"])) ++
        Enum.map(-5..5, &"bar/#{&1}")

    for id <- ids, do: pair(context, id)
    equal!(read(context, "bar/6", "B"), {:error, :unregistered_station}, :bar_scope)

    equal!(
      read(context, "inscription-letter-26", "A"),
      {:error, :unregistered_letter},
      :letter_scope
    )

    %{
      families: index.addresses,
      subaddresses: ids,
      station_locality_families: PrimitiveRegistration.succession_localities()
    }
  end

  defp custody(cards) do
    %{
      turn: TheatreStanding.current_turn(cards),
      receipts: AtRestNativeIII.locative_receipts(cards),
      material: Map.take(cards, ~w(piece filing pocket versions)),
      furnishing: FurnishingSurface.read(cards)
    }
  end

  defp card_walks(cards) do
    for {chart, peer, role} <- [{"A", "B", :ft}, {"B", "A", :tf}],
        {direction, ordinals} <- [{:forward, 0..9}, {:reverse, 9..0//-1}] do
      {rows, _} =
        Enum.map_reduce(ordinals, cards, fn ordinal, state ->
          {:ok, next} = CardMotor.command(state, role, "card", %{"ordinal" => ordinal})
          view = CardMotor.view(next, chart)
          other = CardMotor.view(next, peer)
          seat = EncompassingCards.shared_seat(ordinal, chart, 0)
          equal!(view.card["ordinal"], ordinal, {chart, direction})
          equal!(view.counterpart["id"], other.card["id"], view.card["id"])
          equal!(other.counterpart["id"], view.card["id"], other.card["id"])
          equal!(custody(next), custody(cards), view.card["id"])
          equal!(seat.material_delta, 0, view.card["id"])

          native_face = CardMotor.face(ordinal, "A")
          across_face = CardMotor.face(ordinal, "B")
          native_paths = native_face["paths"]
          across_paths = across_face["across"]
          equal!(length(native_paths), length(across_paths), :card_paths)

          for {path, across} <- Enum.zip(native_paths, across_paths) do
            equal!(length(across), length(path), :card_path_arity)

            for {source, signed} <- Enum.zip(path, across) do
              close!(CardRelationings.point(source, "B"), signed, :card_forward)
              close!(CardRelationings.native_point(signed, "B"), source, :card_inverse)
            end
          end

          {%{
             id: view.card["id"],
             counterpart: view.counterpart["id"],
             from: seat.from,
             toward: seat.toward,
             previous: seat.previous,
             next: seat.next,
             consumer_joint: seat.supported_join
           }, next}
        end)

      ordered = if direction == :forward, do: rows, else: Enum.reverse(rows)

      for [from, toward] <- Enum.chunk_every(ordered, 2, 1, :discard) do
        equal!(from.next.id, toward.id, :card_next)
        equal!(toward.previous.id, from.id, :card_previous)
        close!(from.toward, toward.from, :card_endpoint)
        close!([from.next.endpoint_gap, toward.previous.endpoint_gap], [0, 0], :card_gap)
      end

      %{chart: chart, direction: direction, rows: rows}
    end
  end

  defp helical do
    reference = HelicalNext.reference()
    a = HelicalNext.regarding(reference, "A")
    b = HelicalNext.regarding(reference, "B")
    close!(a.station_step.up, [0, 0.125, 0], :up_a)
    close!(b.station_step.up, [0, 0, -0.125], :up_b)
    close!(a.next_pitch, [0, 1, 0], :pitch_a)
    close!(b.next_pitch, [0, 0, -1], :pitch_b)

    for view <- [a, b], ordinals <- [0..16, 16..0//-1] do
      for ordinal <- ordinals do
        addressed = HelicalNext.regarding_station(reference, view.chart, ordinal)
        station = addressed.station
        native = Enum.at(a.stations, ordinal)
        equal!(addressed.fixed_eye, view.fixed_eye, ordinal)
        equal!(station, Enum.at(view.stations, ordinal), ordinal)
        equal!(station.degrees, ordinal * 45, ordinal)
        equal!(station.sample, 96 - 12 * rem(ordinal, 8), ordinal)
        close!(station.point.inverse, native.point.a, ordinal)

        for {axis, original} <-
              Enum.zip(station.basis ++ [station.ray], native.basis ++ [native.ray]) do
          tip = CardRelationings.native_point(add(station.point.regarded, axis), view.chart)
          close!(sub(tip, station.point.inverse), original, ordinal)
        end

        if ordinal >= 8 do
          prior = Enum.at(view.stations, ordinal - 8)
          close!(sub(station.point.regarded, prior.point.regarded), view.next_pitch, ordinal)
        end
      end

      equal!(HelicalNext.regarding_station(reference, view.chart, 17), nil, :outside_station)
    end

    %{a: a, b: b, gauge_binding: reference.gauge_station_binding}
  end

  defp law(things) do
    phase = BoundedStageOne.phase_registration(things)
    law = ProjectioningLaw.read(phase)
    u = law.u13
    equal!(ProjectioningLawU13.registered?(u), true, :u13)
    equal!(u.locking.remainder, 180 - 135, :angle)
    equal!(length(u.tines), 2, :tines)

    for chart <- ~w(A B) do
      registered = u.charts[chart]

      equal!(
        registered.historical_return,
        Enum.reverse(registered.historical_inverse),
        :u13_return
      )

      close!(CardRelationings.native_point(registered.center, chart), u.center, :u13_center)
    end

    {:error, requirements} = ProjectioningLaw.require_integrated(law)

    {:error, [displaced_pivot]} =
      ProjectioningLaw.require_integrated(%{law | u13: %{u | center: [15, 4, 0]}})

    %{
      order: Enum.map(law.catalogue.letters, &{&1.id, &1.glyph}),
      phase_margin: phase.margin,
      opening: law.opening.address,
      u13: Map.take(u, [:id, :center, :zeroeth, :locking, :historical_return, :actual_return]),
      integrated_refusals: requirements,
      displaced_pivot: displaced_pivot
    }
  end

  defp workshop_projection(context) do
    if Code.ensure_loaded?(ProjectioningLaw) and
         function_exported?(ProjectioningLaw, :workshop_projection, 2) do
      phase = BoundedStageOne.phase_registration(context.things)
      registry = ProjectioningLaw.read(phase)
      basis = HelicalNext.reference()
      original = custody(context.cards)

      reads =
        for chart <- ~w(A B), into: %{} do
          standing =
            BoundedStageOne.context(
              context.build,
              context.geometry_revision,
              "CR-178 independent read-only fixture",
              %{turn: 0},
              context.cards
            )

          reading =
            AtRestConjoint.read(
              context.cards,
              context.things,
              chart,
              %{folder: nil, file: nil},
              basis,
              standing
            )

          tip =
            Enum.find(
              reading.motor_course.interfaces,
              &(&1.toward == "U13 CENTER and four faces")
            )

          passage = tip.reference.workshop_projection.passage
          equal!(ProjectioningLaw.workshop_projection(registry, chart), {:ok, passage}, chart)
          equal!(passage.id, "inscription-letter-13", :letter)
          equal!(passage.center, tip.reference.center, :tip_center)
          equal!(tip.reference.actual_return.finite_line, nil, :mounted_return)
          equal!(reading.motor_course.mounting, nil, :course_mounting)
          equal!(passage.forward.inside && passage.reverse.inside, true, :finite_center)
          close!([passage.forward.parameter, passage.forward.signed], [0.6, 5], :forward)
          close!([passage.reverse.parameter, passage.reverse.signed], [0.4, -5], :reverse)
          native = &CardRelationings.native_point(&1, chart)
          [center, here] = Enum.map(passage.return_toward_here, native)
          close!(center, [15, 3, 0], :center_return)
          close!(here, [15, 3, -3], :workshop_here)

          [from, toward] = passage.approach
          direction = sub(toward, from)
          [a, b | _] = passage.aperture
          displaced = add(from, scale(sub(b, a), 2))

          equal!(
            ProjectioningManifold.incidence(passage.aperture, displaced, direction).inside,
            false,
            :displaced_approach
          )

          stopped = ProjectioningManifold.incidence(passage.aperture, from, scale(direction, 0.5))
          close!([stopped.parameter], [1.2], :stopped_before_center)

          equal!(
            ProjectioningManifold.incidence(passage.aperture, from, [0, 0, 0]),
            nil,
            :same_position
          )

          equal!(custody(context.cards), original, :workshop_custody)
          {chart, %{passage: passage, installed_return: tip.reference.actual_return}}
        end

      letters = InscriptionResolution.letters()
      [first, second | tail] = letters
      reordered = ProjectioningLaw.read(phase, [second, first | tail])
      wrong_letter = %{registry | u13: %{registry.u13 | id: "inscription-letter-5"}}
      wrong_pivot = %{registry | u13: %{registry.u13 | center: [15, 4, 0]}}
      altered_cage = put_in(letters, [Access.at(17), "samples", Access.at(0), "point"], [3, 3, 3])
      changed_source = ProjectioningLaw.read(phase, altered_cage)

      controls =
        for {fixture, chart, label} <- [
              {registry, "C", :foreign_chart},
              {reordered, "A", :reordered_letters},
              {wrong_letter, "B", :wrong_letter},
              {wrong_pivot, "B", :changed_pivot},
              {changed_source, "A", :substituted_geometry}
            ],
            into: %{} do
          {:error, [refusal]} = ProjectioningLaw.workshop_projection(fixture, chart)
          {label, refusal}
        end

      %{
        consumer: "AtRestConjoint.read/6#motor_course",
        reads: reads,
        controls: controls,
        state_before: original,
        state_after: custody(context.cards)
      }
    else
      nil
    end
  end

  defp road(cards) do
    ref = "689d131317b598d255daec239464ac915d81090b"

    path =
      "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/invariant-gallery-cr162-xxv.json"

    {json, 0} = System.cmd("git", ["show", ref <> ":" <> path])
    road = Jason.decode!(json)["retained_02"]["road"]
    gauge = AtRestTableGauge.gauge().section

    comparisons =
      for chart <- ~w(A B), direction <- ~w(forward reverse) do
        orient = if direction == "forward", do: &Function.identity/1, else: &Enum.reverse/1
        comparison = SeamContacts.finite_course(orient.(gauge), orient.(road["path"]), chart)
        equal!(comparison["distinctContacts"], 0, :filed_road)
        equal!(Float.round(comparison["nearest"].residual, 9), 0.756992307, :filed_road)
        equal!(AtRestTableGauge.treadmill_course(cards, "personal", direction), nil, direction)
        %{chart: chart, direction: direction, nearest: comparison["nearest"]}
      end

    %{
      filed_reference: ref <> ":" <> path,
      comparisons: comparisons,
      turn_zero: "acquired Road unavailable in either direction"
    }
  end

  defp seventh(cards) do
    zero = SeventhReference.registered_zero(cards)
    for chart <- ~w(A B), do: equal!(zero[chart].zero.qualified, true, chart)
    native = zero["A"].bar.points

    equal!(
      SeventhReference.ordered_zero(0, Enum.reverse(native), native).qualified,
      false,
      :reversed_zero
    )

    equal!(SeventhReference.ordered_zero(1, native, native).qualified, false, :wrong_zero_ordinal)
    Map.new(zero, fn {chart, row} -> {chart, Map.take(row, [:zero, :cubical, :remainder])} end)
  end
end

output = System.fetch_env!("CR178_EVIDENCE")

File.write!(
  output,
  Jason.encode!(CR178Reciprocal.json_value(CR178Reciprocal.run()), pretty: true) <> "\n"
)

IO.puts("CR-178 exact native checks passed. Evidence written to #{output}.")
