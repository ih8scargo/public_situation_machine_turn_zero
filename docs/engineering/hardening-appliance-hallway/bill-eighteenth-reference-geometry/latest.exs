# Load the changed geometry modules from the exact advancing Git object.
# The caller supplies the Bill checkout as the first argument and the measurement JSON as the second.
[repo, measurements] = System.argv()
revision = "164cf93e58f8561843cc9f8e7e5724ab8b3adcfb"
base = "d15137eb66185f3d844380d266f1666acec24508"
lib = "lib/public_situation_machine_turn_zero/architecture"
names = ~w(helical_next at_rest_harbor groundward_upstanding at_rest_docenting)
module_files = Enum.map(names, &Path.join(lib, &1 <> ".ex"))

{changed, 0} = System.cmd("git", ["diff", "--name-only", base, revision, "--", lib], cd: repo)
true = Enum.sort(String.split(changed, "\n", trim: true)) == Enum.sort(module_files)
extract = Path.join(System.tmp_dir!(), "bill-sx-" <> Base.url_encode64(:crypto.strong_rand_bytes(8), padding: false))
fixture = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
for path <- [fixture | module_files] do
  {content, 0} = System.cmd("git", ["show", "#{revision}:#{path}"], cd: repo)
  file = Path.join(extract, path)
  File.mkdir_p!(Path.dirname(file))
  File.write!(file, content)
end
Code.compiler_options(ignore_module_conflict: true)
{:ok, _, _} = Kernel.ParallelCompiler.compile(Enum.map(module_files, &Path.join(extract, &1)))

alias PublicSituationMachineTurnZero.Architecture.{AtRestDocenting, AtRestScene, CardRelationings, HelicalNext}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

native = Jason.decode!(File.read!(measurements))["native"]
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
course = HelicalNext.reference()
plane = Map.take(native["pivot"]["proposal"]["plane"], ~w(center corners basis))
prepared = %{pocket: native["pivot"]["proposal"]["pocket"], address: [0, 0], preceding: 0,
  draft_revision: native["pivot"]["proposal"]["draftDigest"], documented_source: nil,
  groundward: %{"receiving" => native["pointer"]["four"]["receiving"]}, plane: plane}
acquired = %{pocket: prepared.pocket, address: [0, 0], turn: 1, material: native["acquired"]["material"],
  draft_revision: native["acquired"]["revision"], authored_origin: nil, plane: plane}
read = fn state, stand, chart ->
  {:ok, record} = AtRestDocenting.read(sources, state, course, stand, chart, 1)
  record
end

state = %{prepared: prepared, acquired: acquired}
a0 = read.(%{prepared: nil, acquired: nil}, "ninth-perch", "A")
a6 = read.(state, "six", "A")
a9 = read.(state, "ninth-perch", "A")
b6 = read.(state, "six", "B")
b9 = read.(state, "ninth-perch", "B")

true = a0.bearing.wall == a9.bearing.wall and a0.fixed_eye == a9.fixed_eye
true = a6.station == a9.station and b6.station == b9.station
true = a6.fixed_eye == a9.fixed_eye and b6.fixed_eye == b9.fixed_eye
true = a6.bearing == a9.bearing and b6.bearing == b9.bearing
true = a6.prepared_receiving == b9.prepared_receiving
true = a6.stand.source != a9.stand.source
{:error, refused} = AtRestDocenting.read(sources, %{state | acquired: nil}, course, "ninth-perch", "B", 1)
inverse = Enum.map(b9.bearing.material.plane.corners, &CardRelationings.native_point(&1, "B"))
residual = Enum.zip_with(plane["corners"], inverse, &norm(sub(&1, &2))) |> Enum.max()
true = residual < 1.0e-12

IO.puts(Jason.encode!(%{
  advancing: revision, compiled: module_files, station: a9.station.point, fixed_eye: a9.fixed_eye,
  framing_wall: a9.bearing.wall, native_stand_sources: [a6.stand, a9.stand],
  at_rest_and_staged_wall_equal: true, same_fixed_eye_and_helical_station_within_each_chart: true,
  prepared_unchanged: true, reciprocal_inverse_max: residual, refused_unacquired_b: refused,
  phase: [a0.bearing.phase, a9.bearing.phase, b9.bearing.phase]
}, pretty: true))
