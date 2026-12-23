# Reuse the guarded disposable Gobbs setup and check the Head A read against
# its actual authorized receiver and full persisted Standing.
checkpoint = "99b5a6b5afd259f9c576fa87e88804e50661cff5"
path = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr183/native.exs"
{fixture, 0} = System.cmd("git", ["show", checkpoint <> ":" <> path])
Code.require_file("native-readback.exs", __DIR__)

replacements = [
  {
    "\nreadings = [rows_for.(a, b, ba[\"id\"]), rows_for.(b, a, ab[\"id\"])]",
    "\n" <>
      """
      readings = [rows_for.(a, b, ba["id"]), rows_for.(b, a, ab["id"])]
      inputs = for profile <- [a, b], do: cards.(profile)
      head = EarlineCR183NativeReadback.read(from_a, from_b, readings, inputs)
      """
  },
  {"  browser: result,", "  browser: result,\n  head: head,"}
]

fixture =
  Enum.reduce(replacements, fixture, fn {anchor, replacement}, source ->
    [before, after_anchor] = String.split(source, anchor)
    before <> replacement <> after_anchor
  end)

Code.eval_string(fixture, [], file: path)
