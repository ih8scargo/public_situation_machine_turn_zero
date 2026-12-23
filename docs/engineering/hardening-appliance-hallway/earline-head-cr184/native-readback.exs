defmodule EarlineCR184Readback do
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ProjectioningLaw,
    ProjectioningManifold,
    SameMaterialSource,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  def read(head, peer, head_ship, peer_ship, head_cards, peer_cards) do
    true = head_ship.outward == peer_ship.inward
    true = head_ship.inward == peer_ship.outward
    true = head_ship.outward.receipt != head_ship.inward.receipt
    true = head_ship.outward.term != head_ship.inward.term
    true = head_ship.outward.file != head_ship.inward.file

    two =
      for {label, source, opposite, ship} <-
            [{"Head A FT", head, peer, head_ship}, {"reciprocal TF", peer, head, peer_ship}] do
        charts =
          for chart <- ~w(A B) do
            outward = Map.fetch!(source, {:outgoing, chart})
            inward = Map.fetch!(opposite, {:approaching, chart})
            own = audit(outward, ship.outward, chart)
            reciprocal = audit(inward, ship.outward, chart)
            true = outward.resolution.occurrence == inward.resolution.occurrence
            true = same?(own.hit.point, reciprocal.hit.point)
            true = same?(own.hit.uv, reciprocal.hit.uv)
            [from, toward] = own.directed_rail
            [first, last] = reciprocal.directed_rail
            same_direction? = same?(from, first) and same?(toward, last)
            reverse_direction? = same?(from, last) and same?(toward, first)
            true = same_direction? or reverse_direction?
            sign = if same_direction?, do: 1, else: -1
            true = close?(own.hit.signed, sign * reciprocal.hit.signed)
            parameter = if same_direction?, do: own.hit.parameter, else: 1 - own.hit.parameter
            true = close?(parameter, reciprocal.hit.parameter)

            %{
              chart: chart,
              face: outward.card["id"],
              point: own.hit.point,
              uv: own.hit.uv,
              outgoing_parameter: own.hit.parameter,
              outgoing_signed: own.hit.signed,
              approaching_parameter: reciprocal.hit.parameter,
              approaching_signed: reciprocal.hit.signed,
              height: own.height,
              radial_clearance: own.radial_clearance,
              ordered_receiver: outward.resolution.finite_receiver
            }
          end

        [a, b] = charts
        true = same?(a.point, CardRelationings.native_point(b.point, "B"))
        true = close?(a.outgoing_parameter + b.outgoing_parameter, 1)
        true = close?(a.approaching_parameter + b.approaching_parameter, 1)
        true = close?(a.outgoing_signed, -b.outgoing_signed)
        true = close?(a.approaching_signed, -b.approaching_signed)
        %{origin: label, same_receipt: true, same_file_term_and_road: true, charts: charts}
      end

    [first, second] = two
    separation = norm(sub(hd(first.charts).point, hd(second.charts).point))
    true = separation > 1.0e-9

    nil = VolumetricStanding.registration()["landinging"]["mountedGroundwardBinding"]

    {:error, guards} =
      ProjectioningLaw.require_integrated(
        ProjectioningLaw.read(%{
          opened_yt_toward_yt: nil
        })
      )

    %{
      matched_receipts: two,
      independent_origins_separation: separation,
      own_sources: [source(head_cards, head_ship.outward), source(peer_cards, peer_ship.outward)],
      local_faces: two |> hd() |> Map.fetch!(:charts) |> length(),
      distinct_directions_per_face: 2,
      mounted_faces: 0,
      whole_law_guard: guards
    }
  end

  defp audit(
         %{resolution: %{law: law, occurrence: occurrence, finite_receiver: receiver}},
         line,
         chart
       ) do
    true =
      Map.take(occurrence, [:receipt, :file, :from, :toward, :term, :turn, :station, :chaining]) ==
        Map.take(line, [:receipt, :file, :from, :toward, :term, :turn, :station, :chaining])

    corners =
      Enum.map(line.receiving_geometry.corners, fn point ->
        point
        |> CardRelationings.native_point(line.receiving_geometry.chart)
        |> CardRelationings.point(chart)
      end)

    true = Enum.zip(receiver, corners) |> Enum.all?(fn {a, b} -> same?(a, b) end)
    [a, b, c, d] = corners
    true = Enum.all?([sub(b, a), sub(c, b), sub(d, c), sub(a, d)], &close?(norm(&1), 4))
    [first, last] = law.directed_rail
    hit = ProjectioningManifold.incidence(corners, first, sub(last, first))
    true = hit.inside and hit.parameter > 0 and hit.parameter < 1
    true = same?(hit.point, law.hit.point) and same?(hit.uv, law.hit.uv)
    true = close?(hit.parameter, law.hit.parameter) and close?(hit.signed, law.hit.signed)
    true = law.radial_clearance > 0 and law.height > 0
    law
  end

  defp source(cards, line) do
    %{binding: binding, turn: turn} = SameMaterialSource.read(cards)
    true = binding.file == Map.take(line.file, ~w(id revision))
    true = binding.term == line.term and binding.road["registration"] == line.chaining.road
    pin = turn["succession"]["pin"]
    true = not is_nil(pin) and pin == turn["reciprocalSuccession"]["pinning"]
    %{predecessor: binding.predecessor, turn: binding.turn, pin_verified: true}
  end

  defp close?(a, b), do: abs(a - b) < 1.0e-8

  defp same?(a, b),
    do: length(a) == length(b) and Enum.all?(Enum.zip(a, b), fn {x, y} -> close?(x, y) end)
end
