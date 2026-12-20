// Pipe to a temporary *_test.exs outside the held checkout. Run mix test on line 535.
import {readFileSync} from "node:fs"
const native = readFileSync("test/gobbs_retained_fifth_test.exs","utf8")
const marker = '    assert reading.pocket == next["source"]'
if (native.split(marker).length !== 2) throw Error("Unexpected fixture")
process.stdout.write(native.replace(marker, marker + `
    receiver = reading.wall_calibration.receiver
    [a,b] = for side <- ~w(A B), do: receiver.charts[side].registration["transported"]
    assert length(a) == 4
    assert Enum.map(a, &CardRelationings.point(&1, "B")) == b
    for key <- [:cup_placement,:elected_receiver,:rear_frame,:resounding,:unbuttoning,:material_acceptance],
      do: assert(Map.fetch!(receiver,key) == nil)
    IO.inspect({a,b,receiver.zero_plane_depth,receiver.charts["A"].lines})
    base = ~w(inaugural_coming_aboard successor)
    event = Enum.find_index(cards["events"], &(&1["operation"] == "inaugural_successor"))
    for {path, replacement} <- [
      {base ++ ["door"],"other"}, {base ++ ["source"], first["key"]},
      {base ++ ["address"], [0,1]}, {base ++ ["holding"],"foreign"},
      {base ++ ["sequence"],0}, {base ++ ~w(predecessor commitment),"foreign"},
      {["events",Access.at(event),"reading"],nil},
      {["traversaling_purchase","turns",Access.at(0),"reciprocalSuccession","fifth","phase"],"prospective"}
    ] do
      changed = put_in(cards,path,replacement)
      assert changed != cards
      refute get_in(AtRestStringing.returned_section(changed,@holding), [:wall_calibration,:receiver])
    end
`))
