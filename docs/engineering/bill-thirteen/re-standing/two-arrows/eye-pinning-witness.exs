# Run at c810f1e7214b1aece0d82a61c4e559bd07200ee3:
# MIX_ENV=test mix run --no-start /absolute/path/to/eye-pinning-witness.exs

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  TheatreStanding
}

import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

command = fn cards, operation, request ->
  CardMotor.command(cards, :ft, operation, Map.put(request, "holding", "synthetic"))
end

solve = fn %{"eye" => eye, "projection" => projection} ->
  u = eye["direction"]
  v = projection["direction"]
  between = sub(projection["origin"], eye["origin"])
  normal = cross(u, v)
  denominator = dot(normal, normal)
  assert denominator > 1.0e-10
  t = dot(cross(between, v), normal) / denominator
  s = dot(cross(between, u), normal) / denominator
  p = add(eye["origin"], scale(u, t))
  q = add(projection["origin"], scale(v, s))
  %{parameters: [t, s], point: p, residual: norm(sub(p, q))}
end

{:ok, initial} = command.(CardMotor.initial(), "ordinary_aboard", %{})
crossing = CivicInstrument.source()["cross"]
crossing_corners = Enum.take(hd(crossing["paths"]), 4)
here = ProjectioningManifold.reliable()["here"]["center"]

{_acquired, readings} =
  Enum.reduce([{1, [0.2, 0.1], 9}, {2, [-0.1, 0.15], 18}], {initial, []}, fn
    {turn, address, pivot}, {cards, readings} ->
      prior = TheatreStanding.current_turn(cards)

      {:ok, draft} =
        command.(cards, "ordinary_text", %{
          "text" => "Synthetic Road #{turn}",
          "turn" => "#{turn - 1}"
        })

      request = %{
        "occasion" => FurnishingSurface.ordinary_occasion(draft),
        "action" => "point",
        "along" => 0,
        "pivot" => pivot,
        "address" => address
      }

      {:ok, staged} = command.(draft, "ordinary_regarding", request)
      assert TheatreStanding.current_turn(staged) == prior

      {:ok, elected} = command.(staged, "ordinary_square", %{"index" => 3})
      proposal = FurnishingSurface.ordinary_proposal(elected)
      optical = proposal["opticalPurchase"]
      pocket = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == optical["pocket"]))

      reciprocal =
        EmbodiedRegarding.receiving(pocket, address, pivot, "B", optical["monitorDatum"])

      a = solve.(optical)
      b = solve.(reciprocal)
      reversed = update_in(optical, ["eye", "direction"], &scale(&1, -1))
      assert hd(solve.(reversed).parameters) < 0
      assert Enum.all?(a.parameters, &(&1 > 0))
      assert Enum.all?(b.parameters, &(&1 > 0))
      assert a.residual < 1.0e-9 && b.residual < 1.0e-9
      assert norm(sub(a.point, optical["target"])) < 1.0e-9
      assert norm(sub(a.point, CardRelationings.native_point(b.point, "B"))) < 1.0e-9
      assert optical["directedReceiving"] && reciprocal["directedReceiving"]
      assert_in_delta optical["bearing"], -reciprocal["bearing"], 1.0e-9

      token = FurnishingSurface.token(elected, proposal)
      {:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
      receipt = TheatreStanding.current_turn(acquired)["reciprocalSuccession"]
      assert receipt["opticalPurchase"] == optical
      assert receipt["turn"] == turn
      assert receipt["predecessor"]["turn"] == turn - 1
      expected_pin = if readings == [], do: here, else: hd(readings).acquiredNeedlePoint
      assert norm(sub(receipt["pinning"], expected_pin)) < 1.0e-9
      assert receipt["receivingFitment"]["needle"]["point"] == optical["target"]
      assert norm(sub(receipt["pinning"], optical["target"])) > 1.0e-9
      assert {:error, _} = command.(acquired, "surface_open", %{"token" => token})

      crossing_hits =
        for key <- ["eye", "projection"], into: %{} do
          ray = optical[key]

          {key,
           ProjectioningManifold.incidence(crossing_corners, ray["origin"], ray["direction"])}
        end

      refute crossing_hits["eye"].inside
      refute crossing_hits["projection"].inside
      refute optical["monitorThrough"]

      reading = %{
        turn: turn,
        address: address,
        pivot: pivot,
        bearingA: optical["bearing"],
        bearingB: reciprocal["bearing"],
        eyeA: optical["eye"],
        projectionA: optical["projection"],
        crossingHitsA: crossing_hits,
        meetA: a,
        meetB: b,
        monitorThrough: optical["monitorThrough"],
        receiptPinning: receipt["pinning"],
        acquiredNeedlePoint: receipt["receivingFitment"]["needle"]["point"],
        prior: receipt["predecessor"]
      }

      {acquired, [reading | readings]}
  end)

IO.puts(
  Jason.encode!(%{here: here, crossing: crossing["point"], turns: Enum.reverse(readings)},
    pretty: true
  )
)
