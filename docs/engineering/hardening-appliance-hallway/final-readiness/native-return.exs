alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach
alias PublicSituationMachineTurnZero.Architecture.AtRestNativeIII

origin =
  ResponsiveApproach.initial()
  |> Map.merge(%{
    yaw: 23.0,
    distance: 1.25,
    human_pivot: 30,
    bar_scan: -3,
    table_tilt: 18,
    road_aperture: "footing",
    apron: true
  })

seated = ResponsiveApproach.command(origin, "arrive", %{"id" => "ROOMING/01"})
returned = ResponsiveApproach.command(seated, "return", %{})
true = seated.phase == "re-seated"
true = Map.take(origin, [:yaw, :distance]) == seated.return_to
true = Map.take(origin, [:yaw, :distance]) == Map.take(returned, [:yaw, :distance])

lost =
  Map.keys(origin) |> Enum.filter(&(Map.get(origin, &1) != Map.get(returned, &1))) |> Enum.sort()

true = lost == [:apron, :bar_scan, :human_pivot, :road_aperture, :table_tilt]

{:error, _} =
  AtRestNativeIII.operate(nil, %{}, AtRestNativeIII.initial(), %{"action" => "shake-off"}, nil)

IO.puts(
  Jason.encode!(
    %{
      starting: origin,
      old_native_reseating: seated,
      old_native_return: returned,
      differing_return_fields: lost,
      native_iii_shake_off_dispatch_exists: false
    },
    pretty: true
  )
)
