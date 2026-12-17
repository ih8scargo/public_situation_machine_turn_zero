# Run after the connected confirmation in the isolated synthetic fixture:
# PSM_ASSEMBLY_EVIDENCE=... mix run --no-start -r scripts/thirtieth-at-rest.exs witness.exs BILL_PREDICATE.
alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, AtRestScene, SituatedCamera}

true = AtRestRestep.synthetic?()
Code.require_file(hd(System.argv()))
fixture = System.fetch_env!("PSM_CR109_FIXTURE_FILE") |> File.read!() |> Jason.decode!()

login = fn key ->
  "cr058-harbor-" <> _ = profile = Map.fetch!(fixture, key)

  {:ok, token} =
    CoStewardingProfile.authenticate(profile, "synthetic-private-passphrase",
      preserve_standing: true
    )

  token
end

owner = login.("successor")
visitor = login.("visitor")
{:ok, saved} = Grounding.read(owner)
cards = saved["cardMotor"]
holding = saved["folder"]["id"]
[scope, revision, sequence] = expected = [saved["scope"], saved["revision"], cards["sequence"]]
%{"A" => a, "B" => b} = Grounding.zeroth_issuing(owner, holding, cards, expected)
%{} = a.originating_file
%{} = a.current_file
2 = a.current_file.turn
1 = a.originating_file.turn
true = a.needle_occasion > 0
true = a.current_file.file == a.originating_file.file
true = a.current_file.term != a.originating_file.term
true = a.originating_file == b.originating_file
true = a.current_file == b.current_file
true = a.here != b.here and a.monitor != b.monitor
[] = Map.keys(Grounding.zeroth_issuing(owner, holding, cards, [scope, revision - 1, sequence]))
[] = Map.keys(Grounding.zeroth_issuing(visitor, holding, cards, expected))
changed = put_in(cards, ["piece", "id"], "alternate synthetic material")
[] = Map.keys(Grounding.zeroth_issuing(owner, holding, changed, expected))

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
view = SituatedCamera.tamping_reference(cards, sources, holding)
section = view.material["A"].seventh_assembly
true = section.needle["occasion"] == a.needle_occasion
true = Enum.all?(Map.values(section.issued), &is_nil/1)

for chart <- ~w(A B) do
  {:error, :missing_issuing_source} = Bill.SeventhQualification.check(nil, nil, nil, chart)

  {:error, :missing_completed_closure_or_elected_tone} =
    Bill.SeventhQualification.closure_tone(nil, nil, MapSet.new())
end

File.write!(
  System.fetch_env!("PSM_ASSEMBLY_EVIDENCE"),
  Jason.encode!(
    %{
      issuing: a,
      changedMaterialRefused: true,
      foreignProfileRefused: true,
      staleRevisionRefused: true,
      billPredicate: "missing_issuing_source in A and B",
      closureTone: "missing_completed_closure_or_elected_tone",
      mountedSection: section.issued
    },
    pretty: true
  ) <> "\n"
)
