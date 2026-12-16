# Run in the same private synthetic launch as CR-130. Its preflight and two
# authorized sweeps are unchanged. Only aggregate geometry leaves this check.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestRegarding,
  CardRelationings,
  HeldPurchase,
  NinthPerch,
  ProjectioningManifold,
  SameMaterialSource,
  StorybookingCourse
}

true = AtRestRestep.synthetic?()
{_, pair} = Code.eval_file("test/browser/cr130_fixture.exs")
current = pair[:cards]
owner = pair[:issuer]
visitor = pair[:approaching]
holding = pair[:holding]
cards = current.(owner)
true = cards == pair[:second]
%{binding: binding, turn: turn} = SameMaterialSource.read(cards)
2 = binding.turn
nil = SameMaterialSource.read(current.(visitor))
%{acquired: nil} = AtRestRestep.read(current.(visitor), holding, nil)
receipt = AtRestRestep.read(cards, holding, nil)
perch = NinthPerch.reciprocal_regard()
true = perch.from == NinthPerch.origin()

alias PublicSituationMachineTurnZero.Architecture.{ConjointRegard, HelicalNext}
h = HelicalNext.reference()
[door | _] = ConjointRegard.doors()
election = %{"index" => door.index, "door" => door.id, "source" => door.source, "extent" => ""}

results =
  for side <- ~w(A B) do
    %{state: "acquired", seventh: seventh, turn: 2, pivot: nil} =
      purchase = HeldPurchase.current(cards, side, receipt, true)

    for key <- [
          :turn,
          :pocket,
          :authored_origin,
          :saved_rooming,
          :stringing_custody,
          :seventh_phase,
          :tail,
          :material,
          :draft_revision,
          :address,
          :marks,
          :plane
        ] do
      changed = Map.update!(receipt, :acquired, &Map.put(&1, key, :changed))
      %{state: "unavailable"} = HeldPurchase.current(cards, side, changed, true)
    end

    receiver = AtRestRegarding.receiver(receipt.acquired, side)
    true = receiver.native == turn["plane"]["corners"]
    true = purchase.phase == receipt.acquired.seventh_phase
    true = purchase.continuity.pin == purchase.continuity.purchase_from
    true = purchase.continuity.pin == purchase.continuity.previous.tail
    from = CardRelationings.point(perch.from, side)
    ground = if side == "A", do: perch.direction, else: perch.directionB
    downward = ProjectioningManifold.incidence(seventh, from, ground)
    course = StorybookingCourse.through_section(from, seventh, receiver.corners)

    read = fn rx, held, value ->
      ConjointRegard.attach(
        %{chart: side, receiver: rx, purchase: held},
        %{election | "extent" => value},
        cards,
        h
      ).conjoint
    end

    for {rx, held} <- [
          {nil, purchase},
          {receiver, %{state: "unavailable"}},
          {%{receiver | corners: Enum.reverse(receiver.corners)}, purchase},
          {%{receiver | identity: %{receiver.identity | turn: 1}}, purchase},
          {receiver, %{purchase | phase: nil}},
          {receiver, %{purchase | seventh: Enum.reverse(seventh)}},
          {receiver, %{purchase | seventh: receiver.corners}}
        ] do
      %{current: nil, corners: []} = read.(rx, held, "")
    end

    view = read.(receiver, purchase, "")

    for altered <- [
          Map.delete(cards, "open_tunnels"),
          put_in(cards, ["open_tunnels", turn["aperture"], "openedAt"], 2)
        ] do
      checked = HeldPurchase.current(altered, side, receipt, true)

      result =
        ConjointRegard.attach(
          %{chart: side, receiver: receiver, purchase: checked},
          election,
          altered,
          h
        ).conjoint

      nil = result.current.buttoning
      true = result.current.clip == view.current.clip
    end

    true = Enum.all?(view.current.buttoning.cap, &(&1.margin < 0 and abs(&1.depth) > 1.0e-9))
    true = abs(view.current.paired.length - 0.96) < 1.0e-9
    true = abs(view.coiling.gap - 10.295435882) < 1.0e-9
    true = view.coiling.tangent != view.coiling.last_segment

    for field <- ~w(six developed), indices <- [[2], [1, 2]] do
      replacement =
        update_in(cards, ["traversaling_purchase", "turns"], fn turns ->
          Enum.map(turns, fn t ->
            if t["index"] in indices, do: put_in(t, ["anchored", field], 99.0), else: t
          end)
        end)

      altered =
        ConjointRegard.attach(
          %{chart: side, receiver: receiver, purchase: purchase},
          election,
          replacement,
          h
        ).conjoint

      %{tunnel: nil, cloth: nil, buttoning: nil, paired: nil} = altered.current
      true = altered.current.clip == view.current.clip
    end

    1 = view.current.buttoning.opened
    nil = view.current.buttoning.second_xt_fit
    false = view.current.paired.twist.applied
    nil = view.current.paired.independent_cup
    true = view.current.tunnel.screen == receiver.corners
    true = length(view.current.tunnel.invariant) == 4
    nil = view.current.tunnel.along_through

    true =
      Enum.all?(view.corners, fn row ->
        not row.boundary.inside and Enum.all?(row.boundary.uv, &(abs(&1 - 1) < 1.0e-9)) and
          (side == "A" or row.from == row.corner)
      end)

    ^course = Map.merge(course, view.current.clip.region)
    true = view.current.cloth.inverse < 1.0e-9
    true = view.current.accounts.terminal == view.current.tail["point"]
    1.5 = view.current.accounts.stringing["extent"]
    nil = view.current.accounts.secured
    gauge = view.current.gauge
    nil = gauge["entered"]
    half = gauge["available"] / 2
    trial = read.(receiver, purchase, to_string(half))
    ^half = trial.current.gauge["entered"]
    refused = read.(receiver, purchase, "-1").current.gauge
    nil = refused["entered"]
    true = is_binary(refused["refusal"])
    ^view = read.(receiver, purchase, "")

    %{
      display: %{
        view
        | current:
            Map.take(view.current, [:clip, :cloth, :tail, :tunnel, :phase, :paired, :buttoning])
      },
      pin: purchase.continuity.pin,
      here: purchase.continuity.current.here,
      half: half,
      chart: side,
      turn: purchase.turn,
      phase: purchase.phase,
      from: from,
      screen: receiver.corners,
      seventh: seventh,
      rail: ground,
      rail_incidence: downward,
      through: if(course, do: Map.take(course, [:area, :transit, :endpoint, :inverse, :polygon])),
      pivot: purchase.pivot,
      altered_receipts_refused: 12,
      altered_sections_refused: 7,
      altered_anchors_refused: 4
    }
  end

[a, b] = results
true = abs(a.through.area - b.through.area) < 1.0e-9
true = abs(a.through.transit.parameter - b.through.transit.parameter) < 1.0e-9
true = a.through.transit.parameter > 0 and a.through.transit.parameter < 1
true = a.through.inverse < 1.0e-9 and b.through.inverse < 1.0e-9
true = Enum.all?(results, fn r -> !r.rail_incidence || !r.rail_incidence.inside end)
^cards = current.(owner)
%{binding: ^binding} = SameMaterialSource.read(cards)
File.write!(System.fetch_env!("PSM_CR141_GEOMETRY"), Jason.encode!(results, pretty: true))
