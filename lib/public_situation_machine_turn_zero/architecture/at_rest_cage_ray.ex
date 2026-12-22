defmodule PublicSituationMachineTurnZero.Architecture.AtRestCageRay do
  @moduledoc "The continuing CR-161 Cage, Longhouse and two-way Ray comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ProjectioningManifold,
    ReciprocalOptics,
    TransverseCircuit
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "19a0f762028b5507e8477418934673185d308d05"
  @source "twentieth-c-relationings.json"
  @tolerance 1.0e-9

  def read(reading, tuple) do
    chart = tuple.chart
    sign = &CardRelationings.point(&1, chart)
    paths = CardThreshold.source()["paths"]
    wall = TransverseCircuit.longhouse_wall()
    optics = tuple.gallery_handle.rays
    eye = tuple.zeros.eye
    light = tuple.zeros.light
    wall_face = face(wall.source, wall.face["corners"], sign, eye, light)
    literal = face(@source <> "#/paths/c-pane-near", hd(paths["c-pane-near"]), sign, eye, light)
    slate = face(@source <> "#/paths/c-slate", hd(paths["c-slate"]), sign, eye, light)
    cage = face(@source <> "#/paths/c-cage", hd(paths["c-cage"]), sign, eye, light)

    screen =
      face(
        "ProjectioningManifold.reliable/0#/monitor",
        ProjectioningManifold.reliable()["monitor"]["corners"],
        sign,
        eye,
        light
      )

    center = tuple.center.frames.machine.origin
    upright = ClaspedSections.vector([0, 1, 0], chart)
    [front, rear] = [tuple.ninth_crossing.aperture.near, tuple.ninth_crossing.aperture.far]
    [left, right] = seam = optics.architectural_two.seam
    monitor_seam_center = scale(add(left, right), 0.5)
    here_contact = sign.([3, 2.4, -1.035])
    two = optics.architectural_two.opening
    stop = optics.architectural_two.eye_cut.forward

    %{
      authority: @authority,
      chart: chart,
      cage: %{
        relation: "Bobbining stands FROM WITHIN the CUBICAL Letter Cage THROUGHBY the Slate.",
        slate: slate,
        aperture: cage,
        machine_center: center,
        upright: upright,
        prepared_table: tuple.gallery_handle.handle.placement.toward_table,
        screen_reference: screen,
        body_relative_screen: tuple.gallery_handle.bodies.a.screen_local,
        center_upright_trial:
          passage_trial([slate: slate, cage: cage, screen: screen], center, upright),
        center_reverse_trial:
          passage_trial([screen: screen, cage: cage, slate: slate], center, scale(upright, -1)),
        letter_order:
          Enum.map(tuple.caging.glyphs, fn glyph -> Map.take(glyph, ~w(id index interval)) end),
        retained_letter_count: length(tuple.caging.glyphs),
        curvature_intervals:
          length(reading.turn_regard.projectioning_reference.curvature.intervals),
        clearance:
          Map.take(tuple.cubical.stock, [:ribbon_thickness, :open_axial, :full_edge_excess]),
        mounted_entry_exit: nil,
        required:
          "One same-occurrence signed CENTER and supported upright entry, exit, loaded section and Screen/Road receiving contact."
      },
      longhouse: %{
        office: "Longhouse Gallery Wall AS Near Aperture",
        wall: wall_face,
        literal_near: literal,
        ninth_near: signed_face("NinthPerch.read/0 · front clearance", front, eye, light),
        ninth_far: signed_face("NinthPerch.read/0 · rear clearance", rear, eye, light),
        here_contact: here_contact,
        here_contact_source: "CR-139 retained Longhouse HERE finite contact H",
        monitor_center: monitor_seam_center,
        here_from_monitor: sub(here_contact, monitor_seam_center),
        wall_to_near: %{
          center_delta: sub(literal.center, wall_face.center),
          normal_alignment: dot(literal.normal, wall_face.normal),
          supported_transform: nil
        },
        required:
          "Match the same mounted Wall and finite receiver with an ordered corner frame, support, and the elected Road station."
      },
      road: road(reading.turn_regard.succession, reading.caging_passage.authored, tuple),
      ray: %{
        appointed_closure: "architectural TWO",
        source: optics.architectural_two.source,
        seam: seam,
        opening_reference: Map.take(eye, [:origin, :direction, :source]),
        actual_opening: nil,
        neutral_two_cut: stop,
        neutral_seam_distance: if(stop, do: seam_distance(stop.point, seam)),
        independent_light: Map.take(light, [:origin, :direction, :source]),
        independent_light_at_seam:
          ReciprocalOptics.nearest(%{kind: "line", boundary: seam}, light.origin, light.direction),
        optical_order: %{
          from_here: ["Ray FOR Regarding", "independent Light"],
          reciprocal: ["independent Light", "Ray FOR Regarding"]
        },
        courses: Enum.map(tuple.gallery_handle.gallery.surveyed, &course(&1, two, seam, light)),
        optical_closure: nil,
        human_directed_light_return: :withdrawn,
        common_forward_light: nil,
        machine_regarding_light_binding: nil,
        mechanical_reclasping: nil,
        required:
          "Qualify the machine-side opening and any independent Light contact at the COB S-E-A-M in their own source and phase."
      }
    }
  end

  defp passage_trial(faces, center, direction) do
    Map.new(faces, fn {id, face} ->
      {id, ProjectioningManifold.incidence(face.corners, center, direction)}
    end)
  end

  defp road(occurrence, authored, tuple) do
    acquired = tuple.reseating_purchase.acquired

    if occurrence && authored && acquired do
      %{
        phase: "retained owner-local occurrence",
        turn: occurrence.turn,
        address: acquired.address,
        file: occurrence.authored_course.file,
        term: occurrence.revision,
        predecessor: occurrence.authored_course.preceding,
        retained_turns: occurrence.authored_course.retained_turns,
        shape: occurrence.authored_course.shape,
        oag_arrival: occurrence.oag.arrival,
        order: Enum.map(authored.toe_order, & &1.address),
        adjacencies: length(authored.adjacency),
        geometry: occurrence.road,
        head_tail: Map.take(acquired.section, [:head, :tail, :toes, :receiver, :signed_degrees]),
        budget: acquired.budget,
        material_debit: nil
      }
    else
      %{
        phase: "prepared Regard",
        turn: tuple.state.turn,
        geometry: nil,
        order: [],
        material_debit: nil
      }
    end
  end

  defp course(door, two, seam, light) do
    origin = hd(door.outward)
    target = door.finite.point
    bearing = unit(sub(target, origin))
    reciprocal = scale(bearing, -1)
    position = ProjectioningManifold.incidence(two, target, reciprocal)

    forward =
      position && position.parameter > @tolerance &&
        position.parameter <= norm(sub(target, origin))

    %{
      address: door.id,
      source: door.source,
      from_here: [origin, target],
      toward_here: [target, origin],
      outward_bearing: bearing,
      geometric_return_bearing: reciprocal,
      finite_door: door.finite,
      trial_two: position,
      trial_two_on_return: forward == true and position.inside,
      trial_seam_distance: if(forward, do: seam_distance(position.point, seam)),
      light_to_same_regarded_address: light_to_address(light, target),
      bound_light_leg: nil
    }
  end

  defp light_to_address(light, target) do
    direction = unit(light.direction)
    parameter = max(0.0, dot(sub(target, light.origin), direction))
    closest = add(light.origin, scale(direction, parameter))
    distance = norm(sub(target, closest))

    %{
      parameter: parameter,
      closest: closest,
      distance: distance,
      forward_hit: parameter > @tolerance and distance < @tolerance
    }
  end

  defp seam_distance(point, [a, b]) do
    axis = sub(b, a)
    fraction = dot(sub(point, a), axis) / dot(axis, axis)
    norm(sub(point, add(a, scale(axis, min(1.0, max(0.0, fraction))))))
  end

  defp face(source, corners, sign, eye, light) do
    signed_face(source, Enum.map(Enum.take(corners, 4), sign), eye, light)
  end

  defp signed_face(source, [a, b, c, d] = corners, eye, light) do
    across = sub(b, a)
    upright = sub(d, a)
    normal = unit(cross(across, upright))

    %{
      source: source,
      corners: corners,
      center: scale(add(a, c), 0.5),
      basis: [unit(across), unit(upright), normal],
      normal: normal,
      depth: dot(normal, a),
      width: norm(across),
      height: norm(upright),
      eye_cut: ProjectioningManifold.incidence(corners, eye.origin, unit(eye.direction)),
      light_cut: ProjectioningManifold.incidence(corners, light.origin, unit(light.direction))
    }
  end
end
