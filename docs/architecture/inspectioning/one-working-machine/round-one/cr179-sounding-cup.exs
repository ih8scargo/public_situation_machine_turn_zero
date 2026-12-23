defmodule CR179SoundingCup do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestScene,
    AtRestTheatre,
    CageCensus,
    BoundedStageOne,
    CardRelationings,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningManifold,
    ResponsiveApproach,
    SameMaterialSource,
    TheatreStanding,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.LayeringZeroOpening

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(cards, revision) do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(sources)
    law = ProjectioningLaw.read(phase)
    {:error, missing} = ProjectioningLaw.require_integrated(law)
    true = length(missing) == 5
    {:ok, workshop_a} = ProjectioningLaw.workshop_projection(law, "A")
    {:ok, workshop_b} = ProjectioningLaw.workshop_projection(law, "B")
    close!(workshop_a.center, CardRelationings.native_point(workshop_b.center, "B"))

    parts = InscriptionResolution.letters()
    [n, m] = Enum.slice(parts, 17, 2)
    trailing = List.last(n["samples"])
    leading = hd(m["samples"])
    true = trailing["purchase"] == leading["purchase"] and trailing["purchase"] == 18
    close!(trailing["point"], leading["point"])
    nil = phase.opened_yt_toward_yt.moving_pan_polygon
    nil = law.opening.signed_open_faces
    nil = law.opening.clear_forward_line

    instrument_bar = AtRestOnOn.instrument(sources).bar
    [from, toward] = Computatorium.reference().seam

    %{
      revision: revision,
      station: %{
        turn: TheatreStanding.current_turn(cards),
        acquired: SameMaterialSource.read(cards)
      },
      bar: bar(law, from, toward, instrument_bar),
      opening: %{
        n: n["id"],
        m: m["id"],
        boundary: law.opening.registered_boundary,
        shared_civic_point: trailing["point"],
        civic_faces: Enum.map([n, m], &InscriptionResolution.curved_cage(&1["id"])),
        closed_native_pan_margin: phase.margin,
        opened_phase: phase.opened_yt_toward_yt
      },
      half_turn_and_receiver: half_turn(law, phase, cards),
      corner: corner(sources),
      gallery: gallery(),
      theatre_partition: theatre_partition(),
      workshop_cage_bar: workshop_cage_bar(from, toward),
      workshop: %{a: workshop_a, b: workshop_b},
      mounted_u13: Map.new(law.u13.charts, fn {chart, u} -> {chart, u.mounting} end),
      cup: cup(cards, sources["regarding-eye"].origin, gallery().finite_faces),
      installed_requirements: missing
    }
  end

  defp bar(law, from, toward, instrument_bar) do
    vec = sub(toward, from)
    axis = unit(vec)
    physical_length = norm(vec)
    close!(physical_length, 4)

    stops =
      for k <- 0..26 do
        point = add(from, scale(vec, k / 26))
        reciprocal = CardRelationings.point(point, "B")
        close!(point, CardRelationings.native_point(reciprocal, "B"))
        close!(dot(sub(point, from), axis), k * physical_length / 26)

        %{
          index: k,
          address: k / 26,
          letter_measure: 25 * k / 26,
          signed_staged_extent: k * physical_length / 26,
          a: point,
          b: reciprocal
        }
      end

    letters =
      for letter <- law.catalogue.letters do
        [low, high] = letter.interval
        low_point = add(from, scale(vec, low))
        high_point = add(from, scale(vec, high))
        forward = [low_point, high_point]

        %{
          id: letter.id,
          letter_interval: letter.interval,
          bar_measure: [26 * low, 26 * high],
          a: forward,
          b: Enum.map(forward, &CardRelationings.point(&1, "B")),
          a_reverse: Enum.reverse(forward)
        }
      end

    for row <- letters, {p, q} <- Enum.zip(row.a, row.b) do
      close!(p, CardRelationings.native_point(q, "B"))
    end

    u = Enum.at(stops, 13)
    close!(u.letter_measure, 12.5)
    boundary = 18 / 25
    close!(boundary * 26, 18.72)

    %{
      source: "Computatorium.reference/0 · ordered transverse SEAM",
      distinct_on_on_bar: instrument_bar,
      scope: "prepared affine correspondence on the filed four-EX-TENT staged Bar",
      a: [from, toward],
      signed_reverse_a: [toward, from],
      b: Enum.map([from, toward], &CardRelationings.point(&1, "B")),
      length: physical_length,
      forward: stops,
      reverse_indices: Enum.reverse(Enum.to_list(0..26)),
      letter_intervals: letters,
      n18_m19: %{bar_address: boundary * 26, prepared_point: add(from, scale(vec, boundary))},
      installed_measure: law.extent_correspondence.ordered_signed_measure
    }
  end

  defp half_turn(law, phase, cards) do
    trials = ProjectioningLaw.horn_trials()

    for hand <- [-1, 1], chart <- ["A", "B"] do
      {:ok, response} =
        ProjectioningLaw.horn_regarding(trials, phase, cards, chart, %{
          "ship" => "approaching",
          "hand" => hand
        })

      [first | _] = response.ribbon.trace
      last = List.last(response.ribbon.trace)
      close!(first.degrees, 0)
      close!(last.degrees, hand * 180)
      nil = response.receiving.assent
      nil = response.receiving.physical_face
      nil = response.steering_column.mount

      %{
        chart: chart,
        hand: hand,
        trace: response.ribbon,
        receiving: response.receiving,
        column: response.steering_column,
        installed: law.half_turn
      }
    end
  end

  defp corner(sources) do
    crossing = sources["projectioning-crossing"]

    for chart <- ["A", "B"], name <- ~w(lower-left upper-left upper-right lower-right) do
      read = ProjectioningManifold.corner_regard(crossing, name, chart)
      v = read.selected.direction
      [u, _w, _n] = read.regard.basis
      angle = :math.acos(abs(dot(unit(u), unit(v)))) * 180 / :math.pi()
      close!(angle, 45)

      %{
        chart: chart,
        name: name,
        source: read.source,
        from: read.selected.from,
        center: read.regard.target,
        inverse: scale(v, -1),
        angle: angle,
        half_diagonal: norm(v),
        mounted: read.mounted_registration
      }
    end
  end

  defp theatre_partition do
    world = Computatorium.native_world()
    reading = AtRestTheatre.read(world, ResponsiveApproach.source())
    %{here: [_, cut], across: [cut, _]} = reading.partition
    cells = CageCensus.inventory()
    {here, across} = Enum.split_with(cells, &(Enum.at(&1["center"], 2) < cut))
    true = {length(here), length(across)} == {256, 256}

    touching =
      for cell <- here,
          face <- cell["faces"],
          face["neighbor"],
          Enum.at(face["origin"], 2) == cut and List.last(face["basis"]) == [0, 0, 1],
          do: %{
            from: face["id"],
            oncoming: face["opposite"],
            interface: face["interface"],
            origin: face["origin"],
            basis: face["basis"],
            inverse: face["inverse"]
          }

    true = length(touching) == 64

    %{
      source: "AtRestTheatre.read/2 · rendered HERE and across partition",
      axis: "Z",
      station: cut,
      bounds: reading.partition,
      faces: touching,
      mounted_cage_office: nil
    }
  end

  defp workshop_cage_bar(from, toward) do
    [foot, seat] = Enum.take(Computatorium.native_world()["fixed"]["zero_one"], -2)
    opening = LayeringZeroOpening.build(foot, seat)
    origin = opening.bowstring.outward
    axis = [1, 0, 0]
    chart = fn p -> CardRelationings.point(p, "B") end
    map_to_staged = &add(from, scale(sub(toward, from), &1 / 26))

    cages =
      for piece <- opening.pieces, piece.kind == "cage" do
        {lo, hi} =
          piece.faces
          |> Enum.flat_map(& &1)
          |> Enum.map(&dot(sub(&1, origin), axis))
          |> Enum.min_max()

        %{
          id: piece.id,
          x_interval: [lo, hi],
          leading: face_at(piece.faces, origin, axis, lo),
          trailing: face_at(piece.faces, origin, axis, hi),
          staged_a: Enum.map([lo, hi], map_to_staged),
          staged_b: Enum.map([lo, hi], &(map_to_staged.(&1) |> chart.()))
        }
      end

    true = length(cages) == 25
    [n, m] = Enum.slice(cages, 17, 2)
    Enum.zip_with(n.x_interval, [17, 18], &close!/2)
    Enum.zip_with(m.x_interval, [19, 20], &close!/2)
    u = Enum.at(cages, 12)
    close!(norm(sub(map_to_staged.(13), map_to_staged.(12.5))), 1 / 13)

    %{
      source: "LayeringZeroOpening.build/2 · 25 authored cages over 26 unit positions",
      origin: origin,
      axis: axis,
      anchors: [0, 26],
      cages: cages,
      empty_interval: [18, 19],
      catalogue_boundary: 18 / 25,
      n18_outgoing_face: n.trailing,
      m19_oncoming_face: m.leading,
      forward_gap_a: Enum.map([18, 19], map_to_staged),
      reciprocal_gap_b: Enum.map([19, 18], &(map_to_staged.(&1) |> chart.())),
      u13: %{
        bounds: u.x_interval,
        source_center: 12.5,
        staged_a: map_to_staged.(12.5),
        staged_b: chart.(map_to_staged.(12.5))
      },
      signed_installed_binding: nil
    }
  end

  defp face_at(faces, origin, axis, address) do
    Enum.find(faces, fn face ->
      Enum.all?(face, &(abs(dot(sub(&1, origin), axis) - address) < 1.0e-9))
    end)
  end

  defp gallery do
    doors = ResponsiveApproach.source()["doors"]
    ids = Enum.map(doors, & &1["id"])
    true = length(ids) == 8

    faces =
      for door <- doors do
        reference = CardThreshold.gallery_rotation(door["id"])

        %{
          id: reference.door,
          source: reference.door_source,
          face_source: reference.pretend.opening.source,
          origin: reference.pretend.opening.center,
          basis: reference.pretend.opening.axes,
          a: door["points"],
          b: Enum.map(door["points"], &CardRelationings.point(&1, "B")),
          signed_pivot: reference.pivot,
          inverse_degrees: reference.inverse_degrees,
          mounted_cage: nil
        }
      end

    for face <- faces, {a, b} <- Enum.zip(face.a, face.b) do
      close!(a, CardRelationings.native_point(b, "B"))
    end

    %{ordered_doors: ids, finite_faces: faces, assigned_cage_mount: nil}
  end

  defp cup(cards, eye, surfaces) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    reference = Computatorium.reference()
    [from, toward] = reference.seam
    axis = unit(sub(toward, from))
    [fixed | rest] = Enum.map(proposal["wedgings"], & &1["center"])
    marker_index = Enum.find_index(rest, &(norm(sub(&1, fixed)) > 1.0e-9)) + 1
    state = cards["native"]["A"] |> ResponsiveApproach.restore()
    limit = TransverseRegarding.limit()

    charts =
      for chart <- ["A", "B"], index <- [-limit, -1, 0, 1, limit] do
        pose =
          state
          |> ResponsiveApproach.command("curvature-lock", %{"reference" => "from"})
          |> ResponsiveApproach.command("bar-regarding", %{"station" => Integer.to_string(index)})

        signed = &CardRelationings.point(&1, chart)
        line = TransverseRegarding.locked_curve(reference, pose, proposal, chart)
        mark = Enum.at(line.approaching, marker_index)
        pinned = signed.(fixed)
        close!(line.held, pinned)
        close!(hd(line.approaching), pinned)
        true = line.returning == Enum.reverse(line.approaching)
        close!(line.degrees, index * 45 / limit)

        %{
          chart: chart,
          existing_bar_index: index,
          angle_degrees: line.degrees,
          fixed_mark_origin: pinned,
          fixed_xt: line.axis,
          projected_mark: mark,
          signed_purchase_displacement: sub(mark, signed.(Enum.at([fixed | rest], marker_index))),
          approach: line.approaching,
          exact_read_return: line.returning
        }
      end

    for {a, b} <- Enum.zip(Enum.take(charts, 5), Enum.drop(charts, 5)) do
      close!(a.projected_mark, CardRelationings.native_point(b.projected_mark, "B"))
      close!(a.fixed_xt, axis)

      close!(
        norm(sub(a.fixed_mark_origin, a.projected_mark)),
        norm(sub(b.fixed_mark_origin, b.projected_mark))
      )
    end

    wall =
      for reading <- charts, surface <- surfaces do
        face = Map.fetch!(surface, if(reading.chart == "A", do: :a, else: :b))
        eye_in_chart = CardRelationings.point(eye, reading.chart)
        ray = sub(reading.projected_mark, eye_in_chart)
        incidence = ProjectioningManifold.incidence(face, eye_in_chart, ray)

        %{
          station: reading.existing_bar_index,
          chart: reading.chart,
          door: surface.id,
          source: surface.face_source,
          incidence: incidence,
          on_eye_to_mark_segment:
            incidence != nil and incidence.inside and
              incidence.parameter >= 0 and incidence.parameter <= 1
        }
      end

    for {a, b} <-
          Enum.zip(Enum.filter(wall, &(&1.chart == "A")), Enum.filter(wall, &(&1.chart == "B"))) do
      true = a.door == b.door and a.station == b.station
      true = a.on_eye_to_mark_segment == b.on_eye_to_mark_segment
      if a.incidence && b.incidence, do: close!(a.incidence.parameter, b.incidence.parameter)
    end

    %{
      scope: "represented PRETEND Cup from the held Mark and the existing signed Bar",
      source: "TransverseRegarding.locked_curve/4 · same held owner",
      standing_from: proposal["from"],
      pinned_mark_index: 0,
      candidate_mark_index: marker_index,
      retained_grounding_reference: fixed,
      finite_gallery_see_through: wall,
      motion: charts,
      actual_five_receiver: nil,
      dynamics: nil,
      consequence: nil
    }
  end

  defp close!(a, b) when is_list(a) and is_list(b) do
    true = length(a) == length(b)
    Enum.zip_with(a, b, &close!/2)
  end

  defp close!(a, b), do: true = abs(a - b) < 1.0e-9
end
