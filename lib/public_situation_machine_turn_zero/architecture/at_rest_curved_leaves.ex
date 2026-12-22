defmodule PublicSituationMachineTurnZero.Architecture.AtRestCurvedLeaves do
  @moduledoc "Two directed PRETEND leaves anchored to existing, separately signed NINTH references."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    NinthPerch,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @source "CR-164 · two directed PRETEND leaves"
  @steps 24
  @epsilon 1.0e-9

  def read(tuple, appointed_body) do
    chart = tuple.chart
    point = &CardRelationings.point(&1, chart)
    vector = &sub(point.(&1), point.([0, 0, 0]))
    medium = TraversalingPurchase.medium()
    paths = CardThreshold.source()["paths"]
    [mouth, _neck, _cup] = voicing = hd(paths["c-voice"])
    signed_voicing = Enum.map(voicing, point)
    seat_back = seat_back_faces(NinthPerch.read().groundward.seat_back, point)
    [mouth_ray_start, mouth_ray_end] = paths["c-mouth-to-slate"] |> hd() |> Enum.map(point)
    cage = tuple.cage_ray.cage
    [x, y, z] = CardRelationings.native_point(cage.machine_center, chart)
    location = fn dx, up, dz -> [x + dx, y + up, z + dz] end

    slit = %{
      source: @source <> " · door-shaped CENTER comparator",
      status: :pretend,
      corners:
        Enum.map(
          [
            location.(-0.45, 1.26, 0),
            location.(0.45, 1.26, 0),
            location.(0.45, 1.90, 0),
            location.(-0.45, 1.90, 0)
          ],
          point
        ),
      width: 0.90,
      height: 0.64,
      mount: nil
    }

    [_, mouth_y, mouth_z] = mouth
    [slate_x, slate_y, slate_z] = CardRelationings.native_point(cage.slate.center, chart)

    issuing = [
      [x - 0.13, mouth_y - 0.068, mouth_z - 0.183],
      location.(-0.72, 1.53, 0.30),
      [slate_x + 0.44, slate_y - 0.28, slate_z - 0.52],
      [slate_x + 0.34, slate_y, slate_z]
    ]

    returning = [
      location.(0.20, 1.56, 0),
      location.(0.20, 1.56, -0.23),
      location.(0.78, 1.33, -0.72),
      location.(0.22, 1.25, -0.94)
    ]

    apertures = %{
      slit: slit.corners,
      cage: cage.aperture.corners,
      slate: cage.slate.corners,
      screen: cage.screen_reference.corners,
      seat_back_front: seat_back.front.corners,
      seat_back_rear: seat_back.rear.corners
    }

    hands =
      Map.new(
        [directed: &Function.identity/1, reflected: fn [px, py, pz] -> [2 * x - px, py, pz] end],
        fn {id, hand} ->
          {id,
           %{
             issuing: leaf(Enum.map(issuing, hand), {0.12, 0.64}, point, vector, apertures),
             returning: leaf(Enum.map(returning, hand), {0.16, 0.68}, point, vector, apertures)
           }}
        end
      )

    %{
      chart: chart,
      source: @source,
      posture: :fixed,
      frame: tuple.frame,
      references: %{
        voicing: %{
          points: signed_voicing,
          chest: %{point: appointed_body.body.chest, source: appointed_body.source},
          source: "CardThreshold.source/0 · c-voice: Mouth, Neck, rear Cup",
          status: :registered_reference,
          installed_interface: nil
        },
        seat: %{point: point.(medium["seat"]), source: "TraversalingPurchase.medium/0 · seat"},
        sacral: %{
          point: point.(medium["sacral"]),
          source: "TraversalingPurchase.medium/0 · sacral"
        },
        center: %{point: cage.machine_center, source: "AtRestCenterRegarding · machine CENTER"},
        table: %{
          point: tuple.gallery_handle.handle.placement.toward_table,
          source: tuple.gallery_handle.handle.placement.source
        },
        diameter_center: %{
          point: tuple.five_seven.diameter.center,
          source: tuple.five_seven.diameter.source
        },
        cage: cage.aperture,
        slit: slit,
        slate: cage.slate,
        screen: cage.screen_reference,
        seat_back_front: seat_back.front,
        seat_back_rear: seat_back.rear,
        road: Map.take(tuple.cage_ray.road, [:phase, :turn, :oag_arrival])
      },
      comparison: %{
        center_upright: cage.center_upright_trial,
        mouth_to_slate: %{
          source: "CardThreshold.source/0 · c-mouth-to-slate",
          endpoints: [mouth_ray_start, mouth_ray_end],
          incidence:
            ProjectioningManifold.incidence(
              cage.slate.corners,
              mouth_ray_start,
              sub(mouth_ray_end, mouth_ray_start)
            )
        },
        departure_offset: norm(sub(hd(issuing), mouth)),
        voicing_seat_back:
          Map.new(seat_back, fn {side, face} ->
            segments =
              signed_voicing
              |> Enum.with_index(&%{center: &1, station: &2})
              |> Enum.chunk_every(2, 1, :discard)

            {side, cuts(segments, & &1.center, face.corners)}
          end),
        cap_fixture: %{
          source: "Bill Green XXVI · CR-163 · Native cap → Cage exit",
          commit: "ca6629d62bc709faeedb01acb1f7f563a7076e61",
          projected_margin: -0.840109401
        },
        stock: cage.clearance,
        occupied_cap: nil,
        loading_extent: nil,
        support: nil
      },
      parameters: %{section_height: 0.12, sample_intervals: @steps},
      hands: hands,
      physical_twist: nil,
      physical_transfer: nil
    }
  end

  defp seat_back_faces([[x0, y0, z0], [x1, y1, z1]], point) do
    Map.new([front: max(z0, z1), rear: min(z0, z1)], fn {side, z} ->
      {side,
       %{
         source: "NinthPerch.read/0 · cb:seat-back",
         corners: Enum.map([[x0, y0, z], [x1, y0, z], [x1, y1, z], [x0, y1, z]], point)
       }}
    end)
  end

  defp leaf([a, b, c, d], {narrow, wide}, sign_point, sign_vector, apertures) do
    stations =
      for ordinal <- 0..@steps do
        t = ordinal / @steps
        s = 1 - t
        center = weighted([{a, s ** 3}, {b, 3 * s * s * t}, {c, 3 * s * t * t}, {d, t ** 3}])
        tangent = unit(weighted([{sub(b, a), s * s}, {sub(c, b), 2 * s * t}, {sub(d, c), t * t}]))
        lateral = unit(cross([0, 1, 0], tangent))
        upright = cross(tangent, lateral)
        width = narrow + t * (wide - narrow)
        left = sub(center, scale(lateral, width / 2))
        right = add(center, scale(lateral, width / 2))
        height = scale(upright, 0.06)

        %{
          station: ordinal,
          t: t,
          width: width,
          center: sign_point.(center),
          tangent: sign_vector.(tangent),
          lateral: sign_vector.(lateral),
          upright: sign_vector.(upright),
          left: sign_point.(left),
          right: sign_point.(right),
          section:
            Enum.map(
              [sub(left, height), sub(right, height), add(right, height), add(left, height)],
              sign_point
            )
        }
      end

    extent =
      stations
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.sum_by(fn [first, last] -> norm(sub(last.center, first.center)) end)

    %{
      stations: stations,
      developed_sampled: extent,
      chord: norm(sub(hd(stations).center, List.last(stations).center)),
      slate_chord: cuts([[hd(stations), List.last(stations)]], & &1.center, apertures.slate),
      finite: Map.new(apertures, fn {id, corners} -> {id, section_cuts(stations, corners)} end),
      reverse_finite:
        Map.new(apertures, fn {id, corners} ->
          {id, section_cuts(Enum.reverse(stations), corners)}
        end)
    }
  end

  defp weighted(terms) do
    Enum.reduce(terms, [0, 0, 0], fn {point, weight}, sum -> add(sum, scale(point, weight)) end)
  end

  defp section_cuts(stations, [a, b, _c, d] = corners) do
    pairs = Enum.chunk_every(stations, 2, 1, :discard)
    center = cuts(pairs, & &1.center, corners)
    edges = Enum.map(0..3, fn i -> cuts(pairs, &Enum.at(&1.section, i), corners) end)
    width = norm(sub(b, a))
    height = norm(sub(d, a))

    margins =
      for [%{uv: [u, v]} | _] <- edges,
          do: Enum.min([u * width, (1 - u) * width, v * height, (1 - v) * height])

    %{
      center: center,
      four_corner_tracks: edges,
      sampled_edge_clearance: if(length(margins) == 4, do: Enum.min(margins))
    }
  end

  defp cuts(pairs, select, corners) do
    Enum.flat_map(pairs, fn [first, last] ->
      start = select.(first)
      finish = select.(last)

      with %{parameter: u} = hit <-
             ProjectioningManifold.incidence(corners, start, sub(finish, start)),
           true <- u >= -@epsilon and u <= 1 + @epsilon do
        [Map.put(hit, :station, first.station)]
      else
        _ -> []
      end
    end)
    |> Enum.uniq_by(fn hit -> Enum.map(hit.point, &round(&1 / @epsilon)) end)
  end
end
