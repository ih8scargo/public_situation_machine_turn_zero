alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  DirectedSleeve,
  ReceivedHailing
}

fixture = System.fetch_env!("CR182_GOBBS_EARLIER_FIXTURE")
[setup, _] = fixture |> File.read!() |> String.split("\nwrite = fn name", parts: 2)
{_, vars} = Code.eval_string(setup, [], file: fixture)
get = &Keyword.fetch!(vars, &1)
"ed91a07d515c38f8c0e4f6dfb5bdb8ad5d9d765e" = build = get.(:build)
p = get.(:p)
exchange = get.(:exchange)
invitation = get.(:invitation)

{:ok, %{receipt: receipt}} =
  exchange.(p, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => get.(:reply).guard
  })

{:ok, %{receipt: ^receipt}} = exchange.(p, "metadata", %{"invitation" => invitation})
%{side: "before", distance: distance} = receipt.receiving_gap
true = abs(distance - 0.05394948716770464) < 1.0e-9
native = &CardRelationings.native_point(&1, "B")
section = Enum.map(receipt.receiving.section, native)

reverse =
  Enum.map(
    receipt.receiving.traces,
    &DirectedSleeve.trace(native.(&1.toward), native.(&1.from), section, "A")
  )

%{side: "after", distance: reciprocal} =
  returning = ReceivedHailing.depth_gap(reverse, receipt.bounds)

true = abs(reciprocal - distance) < 1.0e-9
true = receipt.selectioning.stopping == receipt.receiving_gap
nil = receipt.selectioning.accepted_interval
nil = receipt.optical_approach.finite_following.common_forward_point

File.write!(
  Path.join(get.(:scratch), "xxv-retained-stop.json"),
  Jason.encode!(
    %{
      executable: build,
      interval: receipt.bounds,
      forward: receipt.receiving_gap,
      reciprocal: returning,
      selectioning_readback: receipt.selectioning.disposition,
      selected_wedging: receipt.selectioning.selected_wedging,
      finite_common_forward_point: nil,
      accepted_interval: nil
    },
    pretty: true
  ) <> "\n"
)

IO.puts("CR-182 successor recovered the original signed stop")
