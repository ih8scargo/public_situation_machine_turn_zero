Code.require_file("../bill-cr139/camera.exs", __DIR__)

defmodule Bill.Ordered do
  @moduledoc "Read only. Two branches from the same synthetic draft, never two owners."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestRegarding,
    AtRestStorybooking,
    AtRestFitment,
    CardThreshold,
    TraversalingPurchase,
    HelicalNext,
    ProjectioningLaw,
    CardRelationings,
    CollarRegistration,
    FurnishingSurface,
    HeldPurchase,
    ProjectioningManifold,
    ResoundingReadiness,
    ResponsiveApproach,
    SameMaterialSource,
    StandingLandinging,
    TerminalBearinging,
    TheatreStanding,
    VisitingTupleShip
  }

  def branches do
    {stage, first, pending, fresh, command} = Bill139.Camera.pair()
    p = FurnishingSurface.ordinary_proposal(pending)

    retained =
      command.(pending, "surface_open", %{"token" => FurnishingSurface.token(pending, p)})

    {stage, first, pending, fresh, retained}
  end

  defp receiver(source, face, section) do
    view = AtRestRegarding.receiver(source, face)

    approaches =
      Map.new(view.approaches, fn {id, row} ->
        eye = CardRelationings.point(row.eye, face)
        target = CardRelationings.point(row.focus, face)
        direction = Enum.zip_with(target, eye, &-/2)

        {id,
         %{
           origin: eye,
           target: target,
           screen: row.hit,
           seventh: section && ProjectioningManifold.incidence(section, eye, direction)
         }}
      end)

    Map.put(view, :approaches, approaches)
  end

  defp snapshot(cards) do
    r = AtRestRestep.read(cards, "test", nil)
    t = TheatreStanding.current_turn(cards)
    source = SameMaterialSource.read(cards)

    held =
      for face <- ~w(A B), into: %{} do
        row = HeldPurchase.current(cards, face, r, true)
        out = Map.take(row, [:state, :turn, :phase, :seventh, :cap, :pivot])

        recv =
          case row.state do
            "acquired" -> receiver(r.acquired, face, row.seventh)
            "prospective" -> receiver(r.prepared, face, nil)
            "unavailable" -> nil
          end

        {face, Map.put(out, :receiver, recv)}
      end

    current =
      if t do
        {:ok, replay} = AtRestStorybooking.replay(t)
        c = t["reciprocalSuccession"]
        custody = c["stringingCustody"]
        collar = CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], t, "A")
        pose = ResponsiveApproach.restore(cards["native"]["A"])

        views =
          for size <- ~w(whole footing), into: %{} do
            elected = ResponsiveApproach.command(pose, "road-aperture", %{"extent" => size})

            read =
              StandingLandinging.read(
                cards,
                elected,
                FurnishingSurface.ordinary_proposal(cards),
                "A"
              )

            {size, %{plane: read.evidence.road_aperture, outline: read.road_aperture}}
          end

        wedge =
          for face <- ~w(A B), into: %{} do
            v = VisitingTupleShip.regard(cards, face, t["plane"], replay["carried"])
            {face, Map.take(v.wedging, [:openings, :inverse, :basis, :here])}
          end

        %{
          turn: t["index"],
          bearing: t["bearing"],
          anchor: Map.take(t["anchored"], ~w(six developed)),
          received: Map.take(t["plane"], ~w(center corners basis extent)),
          address: t["address"],
          revision: c["revision"],
          material: c["material"],
          phase: AtRestStorybooking.phase(t),
          replay: replay,
          machine: custody["machineDatum"],
          letter: custody["sourceLetter"],
          road: Map.take(c["road"], ~w(registration interval developed path)),
          string: custody["stringing"]["extent"],
          extent: source.binding.reservation.extent,
          pin: c["pinning"],
          tail: c["headTail"]["tail"]["point"],
          sacral: t["sacral"],
          collar: Map.take(collar, ~w(xtToXt xtTowardYt ytTowardYt ytToXt openedAt pinning)),
          apertures: views,
          wedging: wedge
        }
      end

    %{
      current: current,
      views: held,
      prepared:
        r.prepared && Map.take(r.prepared, [:preceding, :prepared_fraction, :aperture_office])
    }
  end

  def read do
    {stage, a, pending, b, r} = branches()
    [old, new] = b["traversaling_purchase"]["turns"]

    cloth =
      CollarRegistration.succession(
        [old],
        old,
        new["plane"],
        hd(CollarRegistration.acquired([old, new], new, "A")["xtTowardYt"])
      )

    readiness = ResoundingReadiness.read(b)
    medium = TraversalingPurchase.medium()
    [sail] = medium["machinePiece"]["fittings"]["sail"]
    helix = HelicalNext.reference()
    pockets = CardThreshold.source()["pockets"] |> Enum.take(2)
    [_, two] = pockets
    true = two["key"] == old["aperture"] and two["key"] == new["aperture"]

    for t <- [old, new] do
      plane =
        ProjectioningManifold.receiving(two, t["address"], t["bearing"], t["precedingPlane"])

      true = plane["corners"] == t["plane"]["corners"]
    end

    corners =
      for face <- ~w(A B), into: %{} do
        {face,
         Enum.map(
           AtRestRegarding.standings(face),
           &Map.take(&1, [
             :id,
             :width,
             :height,
             :basis,
             :signed,
             :through,
             :interior,
             :correspondence
           ])
         )}
      end

    %{
      hands:
        Map.new(ProjectioningLaw.horn_trials(), fn {hand, t} ->
          {to_string(hand), Map.take(t, [:trace, :appointed_hand, :frame])}
        end),
      native: "41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f",
      corners: corners,
      pocketings:
        Enum.map(pockets, &Map.take(&1, ~w(key basis center halfSpans footprint signedRay))),
      cup: medium["soundCup"],
      sail: Enum.take(sail, 4),
      local_cloth:
        CollarRegistration.acquired([old, new], new, "A")["cupToCollar"]
        |> Map.take(~w(cup cupBasis collar collarBasis purchases transported approach)),
      station_points: Enum.map(helix.stations, & &1.point),
      gauge_station_binding: helix.gauge_station_binding,
      mounting: helix.mounted_wheel,
      states: %{
        stage: snapshot(stage),
        first: snapshot(a),
        pending: snapshot(pending),
        fresh: snapshot(b),
        retained: snapshot(r)
      },
      reservation: AtRestFitment.reservations(),
      cloth: cloth,
      transfer: TerminalBearinging.read(b).charts,
      twist: readiness.twist,
      gauge:
        Map.take(readiness.centered_receiver.gauge, [
          :a,
          :b,
          :prior_eye_signed,
          :material_presentation,
          :intermediate_contacts,
          :inverse_residual
        ])
    }
  end
end
