# Run only in the isolated CR130 synthetic environment of 246db583.
fixture = File.read!("test/browser/cr130_fixture.exs")
[prefix, rest] = String.split(fixture, "{:ok, unstarted}", parts: 2)
[course, _] = String.split(rest, "if output =", parts: 2)
for reverse <- [false, true] do
  swap = if reverse, do: "{issuer, approaching} = {approaching, issuer}", else: ""
  Code.eval_string(prefix <> "\n" <> swap <> "\n" <> ~S"""
  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, AtRestSeatBack, ProjectioningManifold}
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
  sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
  alias PublicSituationMachineTurnZero.Architecture.{AtRestInheritedOffices, AtRestOnOn, OrdinaryFraming, FurnishingSurface, NinthPerch}
  f = FurnishingSurface.fifth_projection()
  true = V.norm(V.sub(V.sub(f.point, f.offset),f.table.center)) < 1.0e-12
  IO.inspect({f.zero,f.table.center,sources["here"].origin,f.offset,f.outward,f.point, sources["cob"].origin},label: "registration")
  a = FurnishingSurface.geometry(0)
  b = FurnishingSurface.geometry(1)
  true = a.wall == b.wall and a.pivot_upper != b.pivot_upper and a.pivot_lower != b.pivot_lower
  for {u,l,x,y} <- Enum.zip([a.pivot_upper,a.pivot_lower,b.pivot_upper,b.pivot_lower]) do
    true = abs(V.norm(V.sub(u,l))-V.norm(V.sub(x,y))) < 1.0e-12
  end
  IO.inspect({b.wall,b.pivot,b.axis},label: "swing")
  for p <- [approaching, issuer] do
    c = cards.(p)
    nil = TheatreStanding.current_turn(c)
    for chart <- ~w(A B), id <- ~w(seat table ninth-perch gallery-floor groundward-cylinder transverse-bar pointingable) do
      {:ok, %{chart: ^chart, offices: [_|_]}} = AtRestInheritedOffices.read(id, sources, c, chart)
    end
    {:error,_} = OrdinaryFraming.inspect(c,holding)
    {:error,_} = AtRestOnOn.begin(c,sources,holding,7)
    %{gallery: %{eligible: "ROOMING/01", occupied_material: false, promotion: nil}} = PublicSituationMachineTurnZero.Architecture.AtRestFurnishing.read(sources,c)
    {:ok,%{turn: 0}} = PublicSituationMachineTurnZero.Architecture.AtRestRibbon.prepare(c)
    true = sources["ninth-perch"].registration.perch == NinthPerch.read()
    seat = AtRestSeatBack.read(c, sources)
    [r, other] = seat.receivers
    IO.inspect({seat.from_here,seat.over_across,Map.take(r,[:key,:target,:target_b,:target_return,:center,:flat_offset,:signed_seat_depth,:address,:directed,:native_receipt,:monitor_through]),other.native_receipt})
    {:error, _} = AtRestSeatBack.elect(c, sources, "foreign", r.key)
    {:error, _} = AtRestSeatBack.elect(c, sources, holding, "foreign")
    {:ok, _} = AtRestSeatBack.elect(c, sources, holding, r.key)
    true = r.target_return == r.target
    ray = V.sub(r.center, seat.from_here)
    %{inside: true} = ProjectioningManifold.incidence(r.corners, seat.from_here, ray)
    outside = Enum.zip_with(r.center, hd(r.corners), fn a,b -> 2*b-a end)
    %{inside: false} = ProjectioningManifold.incidence(r.corners, seat.from_here, V.sub(outside,seat.from_here))
    {:ok, _, _} = Grounding.ordinary_resources(p.token, holding, ["garden"], "garden-notes", 0)
    ^c = cards.(p)
    {:ok, _} = AtRestSeatBack.elect(c, sources, holding, other.key)
  end
  """ <> "{:ok, unstarted}" <> (String.replace(course, "p = approaching", "post_hail = cards.(issuer)\np = approaching") |> String.replace( """
  {:ok, _} = author.(issuer, "A repeated A · same File")
  {:ok, _} = author.(approaching, "B distinct File B")
  """, """
  untouched = cards.(issuer)
  {:ok, _} = author.(approaching, "B distinct File B")
  ^untouched = cards.(issuer)
  {:ok, _} = PublicSituationMachineTurnZero.Architecture.AtRestOnOn.begin(cards.(approaching),sources,holding,7)
  ^untouched = cards.(issuer)
  {:ok, _} = author.(issuer, "A repeated A · same File")
  """)) <> """
  true = post_hail == cards.(issuer)
  nil = TheatreStanding.current_turn(b_ready)
  IO.puts("independent preparation and stale refusal passed")
  """)
end

# No issuer authors or hails in this pair.
Code.eval_string(prefix <> ~S"""
untouched = cards.(issuer)
{:ok, _} = author.(approaching,"B first independent draft")
{:ok, _} = AtRestRestep.regard(approaching.token,cards.(approaching),holding,9)
for locality <- ~w(one two) do
  {:ok, room} = Grounding.rooming_fashion(approaching.token,holding,"read",nil)
  {:ok,_} = operate.(approaching,"save",%{"locality" => locality,"digest" => room["stringRevision"]})
end
{:ok, room} = Grounding.rooming_fashion(approaching.token,holding,"read",nil)
true = is_map(room["record"]["two"])
nil = TheatreStanding.current_turn(cards.(approaching))
^untouched = cards.(issuer)
IO.puts("B saved TWO before A authored")
""")
