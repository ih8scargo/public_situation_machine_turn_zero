# Run at exact 840fbe76 with MIX_ENV=test mix run --no-start PATH_TO_WITNESS.
# Optional output path receives the reproducible public reference records.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  InauguralComingAboard,
  ResponsiveApproach,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  "test/cr143_framing_test.exs" |> File.read!() |> Code.string_to_quoted!()

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)
held = fixture.paired
holding = TheatreStanding.current_turn(held)
%{"index" => 2, "reciprocalSuccession" => retained} = holding

close = fn a, b -> norm(sub(a, b)) < 1.0e-12 end
turn = &TheatreStanding.current_turn/1

records =
  for ordinal <- 0..9, {side, opposite, role} <- [{"A", "B", :ft}, {"B", "A", :tf}] do
    {:ok, current} = CardMotor.command(held, role, "card", %{"ordinal" => ordinal})
    start = CardMotor.view(current, side)
    source = start.card
    details = start.account
    counterpart = CardMotor.face(ordinal, opposite)
    true = counterpart["id"] == details["reciprocal"]
    true = source["id"] == CardMotor.view(current, opposite).account["reciprocal"]
    true = counterpart["source"] == source["source"]
    true = CardMotor.view(current, opposite).account["from"] == details["from"]
    true = CardMotor.view(current, opposite).account["toward"] == details["toward"]
    true = source["returnTo"] == counterpart["id"]
    true = source["standing"] == counterpart["standing"]

    true =
      source["across"] ==
        Enum.map(source["paths"], fn path -> Enum.map(path, &CardRelationings.point(&1, "B")) end)

    ordered = source["paths"] |> hd()
    [first | _] = ordered
    last = List.last(ordered)
    perimeter = source["face"]
    true = hd(perimeter) == List.last(perimeter)

    for point <- ordered ++ perimeter ++ [details["from"], details["toward"]] do
      signed = CardRelationings.point(point, "B")
      true = close.(point, CardRelationings.native_point(signed, "B"))
    end

    {:error, _} = CardMotor.command(current, role, "return_reference", %{})
    {:ok, changed} = CardMotor.command(current, role, "regard", %{"delta" => 25})
    shifted = CardMotor.view(changed, side)
    true = shifted.regarding.bearing != start.regarding.bearing

    true =
      CardMotor.view(changed, opposite).regarding == CardMotor.view(current, opposite).regarding

    {:ok, referenced} = CardMotor.command(changed, role, "re_reference", %{})
    {:ok, reference_return} = CardMotor.command(referenced, role, "return_reference", %{})
    true = shifted.regarding == CardMotor.view(reference_return, side).regarding
    {:ok, reciprocal} = CardMotor.command(reference_return, role, "reciprocal", %{})
    true = hd(reciprocal["events"])["reading"]["counterpart"] == counterpart["id"]
    {:ok, returned} = CardMotor.command(reciprocal, role, "return", %{})
    restored = CardMotor.view(returned, side)
    true = start.regarding == restored.regarding and start.cob == restored.cob
    true = source["id"] == restored.card["id"]
    true = turn.(returned) == holding and returned["piece"] == held["piece"]
    true = restored.account["turn"] == returned["sequence"]
    true = Enum.all?(Enum.take(returned["events"], 6), &(&1["consequential"] == false))
    {:error, _} = CardMotor.command(returned, role, "re-step", %{})

    if ordinal < 9 do
      {:ok, next} = CardMotor.command(returned, role, "next", %{})
      true = next["ordinal"] == ordinal + 1 and turn.(next) == holding
      "PRETEND Regarding" = hd(next["events"])["reading"]["authority"]
    else
      {:error, _} = CardMotor.command(returned, role, "next", %{})
    end

    %{
      cardinal: ordinal,
      face: side,
      native:
        Map.take(
          source,
          ~w(id course title register boundary filing standing office source returnTo)
        ),
      subject: Map.take(start.subject, ~w(id name source)),
      signed_account:
        Map.take(
          details,
          ~w(bearing office thing previous reciprocal from toward accepted refused)
        ),
      endpoints: %{
        bearing_chart:
          Enum.map([details["from"], details["toward"]], &CardRelationings.point(&1, side)),
        card_path_chart: Enum.map([first, last], &CardRelationings.point(&1, side)),
        cob_half_native: start.cob
      },
      section: %{
        address: source["id"] <> "#/face",
        perimeter_points_including_closure: length(perimeter),
        landmarks_in_registered_order:
          Enum.map([0, 8, 9, 17], &CardRelationings.point(Enum.at(perimeter, &1), side)),
        path_samples: length(ordered),
        probe_interval: source["probeInterval"],
        profile: source["profile"],
        profile_authority: source["profileAuthority"],
        permanent_stock_length: source["permanentStockLength"],
        anchored_turn: source["anchoredTurnIndex"]
      },
      ordinary_controls: %{
        exact_regarding_return: true,
        originating_held_turn: holding["index"],
        retained_opening: retained["fifth"]["purchase"]["opening"],
        material_file_scope: "synthetic signed fixture; no grant to an independent recipient",
        actual_receipt_unchanged: true,
        chart_is_local_regarding: true,
        adjacent_step: if(ordinal < 9, do: "PRETEND Regarding", else: "refused"),
        unregistered_re_step: "refused",
        absent_reference_return: "refused"
      }
    }
  end

20 = length(Enum.uniq_by(records, & &1.native["id"]))

output = %{
  executable: "840fbe7603c3d441cdea07ab70bf738b9475e1b8",
  scope:
    "Deterministic exact native Card Motor; signed local A/B readback; analytical sections; no independently elected private recipient or mounted acquisition",
  basis: CardRelationings.source()["chart"],
  common_material_scope: %{
    held: Map.take(retained, ~w(turn material revision authoredHead tailLink pinning)),
    term_and_synthetic_file:
      Map.take(retained["stringingCustody"], ~w(term authoredSource pocket turn)),
    ordered_road:
      Map.take(retained["road"], ~w(registration developed interval receivingAddress)),
    source_note:
      "Synthetic fixture only. The Card source and material File revision are distinct.",
    opening: retained["fifth"]["purchase"]["opening"],
    tenth_datum:
      Map.take(retained["stringingCustody"]["machineDatum"], ~w(office zeroA zeroB sixthSource))
  },
  account_turn_note:
    "CardMotor.view account turn is the Motor sequence in this read; originating_held_turn names actual material TURN.",
  faces: records
}

case System.argv() do
  [destination] -> File.write!(destination, Jason.encode!(output, pretty: true) <> "\n")
  [] -> :ok
end

IO.puts("20 unique signed faces; 20 native Regarding/Return checks on the held material TURN")
