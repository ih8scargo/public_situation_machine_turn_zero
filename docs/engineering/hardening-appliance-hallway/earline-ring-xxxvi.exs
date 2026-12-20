# Run only under the CR130 disposable synthetic launch. Keep profiles private.
path = "test/browser/cr130_fixture.exs"
[course, _] = String.split(File.read!(path), "# Optional inspection of this exact pair", parts: 2)
[before, after_replay] = String.split(course, "  %{turn: turn, binding: material} = source")
course = before <> "  ^next = cards.(profile)\n  %{turn: turn, binding: material} = source" <> after_replay
Code.eval_string(course)
IO.puts("Synthetic succession and receipt replay checked")
System.delete_env("PSM_B_PREPARATION_EVIDENCE")
[setup, _] = String.split(course, "{:ok, %{receipt: receipt}} =", parts: 2)
Code.eval_string(setup <> ~S"""
a0 = cards.(issuer)
{:ok, %{response: "declined"}} = exchange.(p, "respond", %{"answer" => "declined",
  "invitation" => invitation, "guard" => reply.guard})
^a0 = cards.(issuer)
^b_ready = cards.(p)
{:ok, %{receipts: []}} = Grounding.situation_pathway(p.token, holding, expected.(p), "read", %{})
""")
IO.puts("Decline checked")
File.write!(System.fetch_env!("PSM_EVIDENCE"), Jason.encode!(PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.reliable()))
