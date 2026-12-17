# Run with MIX_ENV=test mix run --no-start witness.exs EARLINE_WITNESS.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestOnOn,
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  ResponsiveApproach,
  SensoryRegarding,
  SeventhStaging,
  SituatedCamera,
  TheatreStanding
}

{_, bindings} = Code.eval_file(hd(System.argv()))
second = Keyword.fetch!(bindings, :second)
fixture = Keyword.fetch!(bindings, :fixture)
pose = ResponsiveApproach.restore(second["native"]["A"])
regarding = %{pose | bar_scan: 1}
holding = TheatreStanding.current_turn(second)["ship"]
signed_before = TheatreStanding.current_turn(second)
stage_token = SeventhStaging.token(second, regarding)
true = is_binary(stage_token)

{:ok, staged} =
  CardMotor.command(second, :ft, "stage_seventh", %{
    "holding" => holding,
    "token" => stage_token,
    "regarding" => regarding
  })

^signed_before = TheatreStanding.current_turn(staged)

%{turn: 2, carried_fraction: 0, prepared: %{fraction: 0.2}, filed: nil} =
  prepared = AtRestRestep.read(staged, holding, nil).seventh_staging

candidate = fixture.draft.(staged, "Test a signed nonzero Bar staging", 2)
token = FurnishingSurface.token(candidate, FurnishingSurface.ordinary_proposal(candidate))
authorization = %{"holding" => holding, "token" => token, "regarding" => regarding}
{:error, _} = CardMotor.command(candidate, :ft, "surface_open", authorization)

{:ok, filed} =
  CardMotor.command(
    candidate,
    :ft,
    "surface_open",
    Map.put(authorization, "staging", SeventhStaging.id(SeventhStaging.current(staged)))
  )

%{turn: 3, carried_fraction: 0, prepared: nil, filed: %{fraction: 0.2}} =
  observed = AtRestRestep.read(filed, holding, nil).seventh_staging

true = observed.filed == prepared.prepared
%{"seven" => seven} = SeventhStaging.current(staged)

comparison =
  SensoryRegarding.ratio(
    seven["three"]["reliable"],
    seven["four"]["developed"],
    seven["particular"]
  )

{:ok, measured} = AtRestOnOn.comparison(comparison, %{hz: 440, level: 0.05})
true = measured["endpoint"] == 440 * comparison["ratio"]
nil = measured["secure"]

%{office: "retained-tunnel", carried: 0} =
  AtRestStorybooking.phase(TheatreStanding.current_turn(filed))

false = Map.has_key?(AtRestRestep.read(filed, "foreign holding", nil), :seventh_staging)

altered =
  update_in(filed, ["traversaling_purchase", "turns", Access.at(-1)], fn turn ->
    put_in(turn, ~w(seventhStaging staged fraction), 0.8)
  end)

nil = SeventhStaging.observation(altered, holding)

persisted = filed |> Jason.encode!() |> Jason.decode!()
^observed = AtRestRestep.read(persisted, holding, nil).seventh_staging

sixth = Keyword.fetch!(bindings, :sixth)
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
read = fn cards -> SituatedCamera.tamping_reference(cards, sources, holding).material end
a = read.(sixth)["A"].table_projection
b = read.(sixth)["B"].table_projection
table = sixth["piece"]["ordinaryTable"]
true = a.ordinary.source == b.ordinary.source and a.ordinary.source == table["tableSource"]
true = a.ordinary.filed_pivot == table["table"] and a.from != a.ordinary.filed_pivot
true = b.ordinary.filed_pivot == CardRelationings.point(a.ordinary.filed_pivot, "B")
true = a.ordinary.prospective.pivot == a.ordinary.filed_pivot

pose = ResponsiveApproach.restore(sixth["native"]["A"])
tilted = ResponsiveApproach.command(pose, "tip-table", %{"delta" => 12})
pretend = put_in(sixth, ~w(native A), tilted)
t = read.(pretend)["A"].table_projection
true = t.ordinary.prospective.degrees == 12
true = t.ordinary.prospective.rim != a.ordinary.prospective.rim
true = t.ordinary.prospective.pivot == a.ordinary.prospective.pivot
true = t.ordinary.filed_rim == a.ordinary.filed_rim
true = Map.delete(t, :ordinary) == Map.delete(a, :ordinary)
true = TheatreStanding.current_turn(pretend) == TheatreStanding.current_turn(sixth)
true = pretend["piece"] == sixth["piece"]

unbound_piece = put_in(sixth["piece"], ~w(ordinaryTable tableSource entry), "other table")

unbound = %{
  sixth
  | "piece" => unbound_piece,
    "versions" => [unbound_piece | tl(sixth["versions"])]
}

nil = read.(unbound)["A"].table_projection.ordinary

File.write!(
  System.fetch_env!("PSM_CLOSURE_EVIDENCE"),
  Jason.encode!(
    %{
      prepared: prepared,
      filed: observed,
      elected_comparison: %{
        ratio: comparison["ratio"],
        endpoint: measured["endpoint"],
        secure: measured["secure"]
      },
      foreign_and_changed_occasion_refused: true,
      exact_persisted_observation: true,
      table: %{
        turn: a.ordinary.turn,
        source: a.ordinary.source,
        filed_pivot: a.ordinary.filed_pivot,
        handle_pivot: t.ordinary.prospective.pivot,
        rim_changed: true,
        structural_inverse_preserved: true,
        unbound_table_refused: true
      }
    },
    pretty: true
  ) <> "\n"
)
