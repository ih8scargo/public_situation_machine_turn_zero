alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene, CardMotor, CardRelationings, HelicalNext, ProjectioningLaw, TheatreStanding
}

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
initial = CardMotor.initial()
close = fn a, b -> Enum.zip(a, b) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-10 end) end
selector = fn role, state, ordinal ->
  {:ok, selected} = CardMotor.command(state, role, "card", %{"ordinal" => ordinal})
  nil = TheatreStanding.current_turn(selected)
  nil = selected["piece"]
  ^ordinal = selected["ordinal"]
  selected
end

orders =
  for {chart, role} <- [{"A", :ft}, {"B", :tf}], {direction, ordinals} <- [{:forward, 0..9}, {:reverse, 9..0}] do
    {ids, _} =
      Enum.map_reduce(ordinals, initial, fn ordinal, state ->
        selected = selector.(role, state, ordinal)
        {CardMotor.view(selected, chart).card["id"], selected}
      end)

    %{chart: chart, direction: direction, cards: ids}
  end

crosswalk =
  for ordinal <- 0..9, {chart, role} <- [{"A", :ft}, {"B", :tf}] do
    selected = selector.(role, initial, ordinal)
    view = CardMotor.view(selected, chart)
    card = view.card
    geometry = view.subject
    point = &CardRelationings.point(&1, chart)
    signed_paths = Enum.map(card["paths"], fn path -> Enum.map(path, point) end)
    true = Enum.map(card["paths"], &length/1) == Enum.map(card["across"], &length/1)

    residual =
      for {a, b} <- Enum.zip(Enum.flat_map(card["paths"], & &1), Enum.flat_map(card["across"], & &1)),
          {x, y} <- Enum.zip(CardRelationings.point(a, "B"), b), reduce: 0.0 do
        maximum -> max(maximum, abs(x - y))
      end

    true = residual < 1.0e-9
    true =
      Enum.zip(Enum.flat_map(card["paths"], & &1), Enum.flat_map(signed_paths, & &1))
      |> Enum.all?(fn {native, signed} -> close.(native, CardRelationings.native_point(signed, chart)) end)

    next =
      if ordinal < 9 do
        {:ok, state} = CardMotor.command(selected, role, "next", %{})
        nil = TheatreStanding.current_turn(state)
        CardMotor.view(state, chart).card["id"]
      end

    {:ok, returned} = CardMotor.command(selected, role, "return", %{})
    nil = TheatreStanding.current_turn(returned)
    ^ordinal = returned["ordinal"]

    %{
      ordinal: ordinal, chart: chart, id: card["id"], rail: card["register"], occupying: geometry["id"] || card["object"],
      declaredObject: card["object"], title: card["title"], office: card["office"], standing: card["standing"],
      indexedInterval: card["boundary"], previous: view.previous && view.previous["id"], next: next,
      reciprocalReturn: card["returnTo"], authoredSource: card["source"], subjectSource: geometry["source"],
      geometry: %{anchor: if(geometry["point"], do: point.(geometry["point"])),
        rail: hd(signed_paths), subjectBoundary: if(geometry["paths"], do: Enum.map(hd(geometry["paths"]), point)),
        inverseResidual: residual},
      law: %{authority: law.authority, obligations: law.obligations, installedReceiver: law.gallery.signed_cage_mount,
        opening: law.opening, localBinding: nil},
      consumers: %{card: "CardMotor.view/2", account: "CardRelationings.account/2",
        geometry: "CardMotor.native_subject/1",
        threshold: "CardThreshold.read/3", thresholdReady: view.threshold_c.ready,
        finiteReceiver: view.threshold_c.reference, signedReturn: "CardMotor.command/4 · return",
        operations: view.account["accepted"]},
      relation: cond do
        ordinal in [8,9] -> "native subject refinement of archived ninth object"
        chart == "B" -> "reciprocal read"
        true -> "registered read-only subject"
      end
    }
  end

true = length(crosswalk) == 20
true = length(Enum.uniq_by(crosswalk, & &1.id)) == 20
false = Enum.at(crosswalk, 0).id == Enum.at(crosswalk, 2).id
false = Enum.at(crosswalk, 0).id == Enum.at(crosswalk, 1).id
helix = HelicalNext.reference()

scene = AtRestScene.read().things |> Enum.map(&Map.take(&1, [:id, :label, :source, :kind]))

result = %{nativeWitnessBuild: build, cards: crosswalk, traversals: orders, sceneLocalities: scene,
  chart: CardRelationings.source()["chart"], helical: Map.take(helix, [:source,:stations,:gauge_station_binding]),
  authoredLaw: Map.take(law, [:authority,:obligations,:opening,:extent_correspondence,:gallery]),
  requiredLawOperands: ProjectioningLaw.require_integrated(law) |> elem(1)}
File.write!(System.fetch_env!("GOBBS_CR177_CROSSWALK"), Jason.encode!(result, pretty: true) <> "\n")
