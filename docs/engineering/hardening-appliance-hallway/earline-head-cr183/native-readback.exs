defmodule EarlineCR183NativeReadback do
  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    SameMaterialSource,
    TraversalingPurchase,
    ProjectioningLaw,
    ProjectioningManifold,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, scale: 2, sub: 2]

  def read(from_a, from_b, [[head_a, head_b], [peer_a, peer_b]], [head_cards, peer_cards]) do
    landinging = VolumetricStanding.registration()["landinging"]
    nil = landinging["mountedGroundwardBinding"]

    {:error, law_holds} =
      ProjectioningLaw.require_integrated(ProjectioningLaw.read(%{opened_yt_toward_yt: nil}))

    here = face(from_a.outward, "A", landinging)
    across = face(from_b.outward, "B", landinging)

    true =
      here.receipt != across.receipt and from_a.outward.from != from_b.outward.from and
        here.term != across.term

    true = near?(here.direct.parameter + across.direct.parameter, 1.0)
    true = near?(here.direct.signed, -across.direct.signed)
    true = points_near?(here.native_point, across.native_point)

    for {native, audited} <- [{peer_a, here}, {head_b, across}] do
      true = native.resolution.occurrence.receipt == audited.receipt
      true = points_near?(native.resolution.law.hit.point, audited.face_point)
      true = near?(native.resolution.law.hit.parameter, audited.direct.parameter)
      true = near?(native.resolution.law.hit.signed, audited.direct.signed)
    end

    true = head_a.resolution.occurrence.receipt == head_b.resolution.occurrence.receipt
    true = peer_a.resolution.occurrence.receipt == peer_b.resolution.occurrence.receipt

    provenance =
      for {cards, line} <- [{head_cards, from_a.outward}, {peer_cards, from_b.outward}] do
        %{binding: binding, turn: turn} = SameMaterialSource.read(cards)
        %{"turns" => turns} = TraversalingPurchase.course(cards)
        %{"index" => 1, "preceding" => 0} = List.last(turns)
        true = binding.term == line.term and binding.road["registration"] == line.chaining.road
        true = binding.file == Map.take(line.file, ~w(id revision))
        pin = turn["succession"]["pin"]
        true = not is_nil(pin) and pin == turn["reciprocalSuccession"]["pinning"]

        %{
          predecessor_turn: binding.predecessor,
          current_turn: binding.turn,
          source_file: binding.file["id"],
          authored_term_verified: true,
          acquired_pin_verified: true
        }
      end

    %{
      own_receipts: Enum.map([here, across], &Map.drop(&1, [:file, :term, :receipt, :road])),
      provenance: provenance,
      independently_addressed: true,
      whole_law_holds: law_holds,
      registered_faces: length(for n <- 0..9, chart <- ~w(A B), do: CardMotor.face(n, chart)),
      installed_faces: 2,
      local_law_executions: 2
    }
  end

  defp face(line, chart, landinging) do
    %{chart: receiver_chart, corners: corners} = line.receiving_geometry
    card = CardMotor.face(6, chart)
    source_card = CardMotor.face(6, "A")
    [rail | _] = source_card["paths"]
    [first, last] = Enum.slice(rail, 3, 2)
    ordered = if chart == "A", do: [first, last], else: [last, first]

    [from, toward] = Enum.map(ordered, &CardRelationings.point(&1, receiver_chart))
    direction = sub(toward, from)
    direct = ProjectioningManifold.incidence(corners, from, direction)
    reverse = ProjectioningManifold.incidence(corners, toward, scale(direction, -1))
    true = finite?(direct) and finite?(reverse)
    true = near?(direct.parameter + reverse.parameter, 1.0)
    true = near?(direct.signed, -reverse.signed)
    true = points_near?(direct.point, reverse.point)
    true = points_near?(direct.uv, reverse.uv)

    shifted = add(from, scale(direction, 2))
    behind = ProjectioningManifold.incidence(corners, shifted, direction)
    true = behind.parameter < 0 and not finite?(behind)
    short = ProjectioningManifold.incidence(corners, from, scale(direction, direct.parameter / 2))
    true = short.parameter > 1 and not finite?(short)
    [corner_a, corner_b, _, corner_d] = corners
    parallel = sub(corner_b, corner_a)
    nil = ProjectioningManifold.incidence(corners, from, parallel)
    exterior = add(from, scale(sub(corner_d, corner_a), 2))
    outside = ProjectioningManifold.incidence(corners, exterior, direction)
    false = outside.inside

    native_point = CardRelationings.native_point(direct.point, receiver_chart)
    [px, py, pz] = native_point
    [bx, by, bz] = landinging["base"]
    [_, ty, _] = landinging["top"]
    radial = :math.sqrt((px - bx) ** 2 + (pz - bz) ** 2)
    clearance = landinging["diameter"] / 2 - radial
    true = clearance > 0 and py > by and py < ty

    %{
      card: card["id"],
      chart: chart,
      face_point: CardRelationings.point(native_point, chart),
      native_point: native_point,
      source: "priv/grounding/eighteenth/configurationings.json",
      rail_indices: if(chart == "A", do: [3, 4], else: [4, 3]),
      station_interval: [6, 7],
      ordered_signed_rail: [from, toward],
      receiver_chart: receiver_chart,
      receiving_square: corners,
      direct: direct,
      reverse: reverse,
      landinging: %{radial: radial, clearance: clearance, height: py - by},
      receipt: line.receipt,
      file: line.file,
      term: line.term,
      turn: line.turn,
      station: line.station,
      road: line.chaining.road,
      finite_controls: ~w(behind stopped parallel outside)
    }
  end

  defp finite?(read), do: read.inside && read.parameter > 0 && read.parameter < 1
  defp near?(a, b), do: abs(a - b) < 1.0e-8
  defp points_near?(a, b), do: Enum.zip(a, b) |> Enum.all?(fn {p, q} -> near?(p, q) end)
end
