import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"

// Run from Gobbs's exact b020fb10 checkout with compiled Elixir dependencies.
const head = execFileSync("git", ["rev-parse", "HEAD"], {encoding:"utf8"}).trim()
assert.equal(head, "b020fb100c7c14b5d587a56339700d541eace069")
const probe = String.raw`
alias PublicSituationMachineTurnZero.Architecture.StorybookingCourse
square = fn z -> [[-1.0,-1.0,z],[1.0,-1.0,z],[1.0,1.0,z],[-1.0,1.0,z]] end
origin = [0.0,0.0,0.0]
[near,far,eighth] = openings = Enum.map([2.0,4.0,8.0],square)
forward = StorybookingCourse.visible(origin,square.(1.0),openings,"A")
late = StorybookingCourse.visible(origin,square.(6.0),openings,"A")
nil = StorybookingCourse.visible(origin,square.(1.0),[far,near,eighth],"A")
~w(seventh near far eighth) = forward.order
~w(near far seventh eighth) = late.order
true = Enum.all?(forward.hits ++ late.hits,& &1.inside)
true = forward.inverse < 1.0e-9 and late.inverse < 1.0e-9
IO.puts(Jason.encode!(%{scope: "synthetic nested finite squares", origin: origin,
  named_forward_order: forward.order, post_perch_seventh_accepted_order: late.order,
  signed_parameters_forward: Enum.map(forward.hits,& &1.parameter),
  signed_parameters_late: Enum.map(late.hits,& &1.parameter),
  reverse_near_far_refused: true, inverses: [forward.inverse,late.inverse]}))
`
process.stdout.write(execFileSync("mix", ["run", "--no-start", "--no-deps-check", "-e", probe], {
  encoding:"utf8"
}))
