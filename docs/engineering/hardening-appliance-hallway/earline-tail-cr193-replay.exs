alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestScene,
  CardRelationings,
  ContinuityProduction,
  ProjectioningManifold,
  SituatedCamera
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2]

database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = database
^database = System.fetch_env!("PSM_TEST_DATABASE")
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"2a99951db28d0df9616845ee38265df1bcc78647" = String.trim(revision)
app = :public_situation_machine_turn_zero
Application.put_env(app, :dev_routes, true)

Application.put_env(app, :private_machine,
  database: database,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true
)

archive = fn commit, path ->
  {json, 0} = System.cmd("git", ["show", commit <> ":" <> path])
  Jason.decode!(json)
end

body =
  archive.(
    "e4131b805e4a64642c4e7734697cf418113f96ee",
    "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  )

landmarks = body["landmarks"]
historic_across = body["reciprocalLandmarks"]

# Rounded moved-FOUR Eye/Light A positions from the CR-148 archived table.
eye = [4.584612031, 1.63, -1.703499248]
light = [4.766750718, 2.215672371, -0.968804314]
h1 = add(eye, scale(sub(light, eye), 0.25))
h3 = add(eye, scale(sub(light, eye), 0.75))
%{"target" => wheel, "outer_reach" => 0.583} = body["hands"]["grip to Wheel"]

native_vector = fn signed ->
  sub(CardRelationings.native_point(signed, "B"), CardRelationings.native_point([0, 0, 0], "B"))
end

hands =
  for side <- ~w(L R), into: %{} do
    points = for name <- ~w(shoulder elbow wrist fingers), do: Map.fetch!(landmarks, side <> name)

    for {name, [x, y, z] = point} <- Enum.zip(~w(shoulder elbow wrist fingers), points) do
      true =
        norm(sub(point, CardRelationings.native_point(CardRelationings.point(point, "B"), "B"))) <
          1.0e-12

      true = norm(sub(historic_across[side <> name], [6 - x, y, -6 - z])) < 1.0e-12
    end

    edges = Enum.zip(points, tl(points)) |> Enum.map(fn {from, toward} -> sub(toward, from) end)
    signed_edges = Enum.map(edges, fn [x, y, z] -> [x, z, -y] end)

    true =
      Enum.zip(edges, signed_edges)
      |> Enum.all?(fn {a, b} -> norm(sub(a, native_vector.(b))) < 1.0e-12 end)

    [shoulder, _, wrist, _] = points

    # Both hands compare against the same archived target at a time. These
    # vectors measure displacements only. No Index ray or local pivot is inferred.
    comparisons =
      for {name, target} <- [{"Wheel", wheel}, {"H¼", h1}, {"H¾", h3}], into: %{} do
        d = norm(sub(target, shoulder))

        {name,
         %{
           target: target,
           wrist_to_target_a: sub(target, wrist),
           shoulder_distance: d,
           reach_margin: 0.583 - d
         }}
      end

    true = comparisons["Wheel"].reach_margin > 0
    true = comparisons["H¼"].reach_margin < 0 and comparisons["H¾"].reach_margin < 0

    {side,
     %{
       wrist_a: wrist,
       wrist_b: CardRelationings.point(wrist, "B"),
       archived_reciprocal_wrist: historic_across[side <> "wrist"],
       segment_lengths: Enum.map(edges, &norm/1),
       comparisons: comparisons
     }}
  end

true = abs(hands["L"].comparisons["H¼"].shoulder_distance - 2.076429621) < 1.0e-8
true = abs(norm(sub(h1, h3)) - 0.478529851) < 1.0e-8

# The portable Head A artifact permits a source inverse only. No session or
# authorized authenticated owner for that original row is assumed here.
head_a =
  archive.(
    "0c6511520a7e2ab2fcc5ebd4165aa6c1f9e9fb52",
    "docs/engineering/hardening-appliance-hallway/earline-head-cr192/evidence.json"
  )

matched = head_a["matched_original_head_a_a_first"]
%{"a" => ha, "b" => hb} = matched["charts"]

for {pa, pb} <- [
      {ha["receiver"]["center"], hb["receiver"]["center"]},
      {hd(ha["prefix"])["point"], hd(hb["prefix"])["point"]}
    ] do
  true = norm(sub(pa, CardRelationings.native_point(pb, "B"))) < 1.0e-9
end

true = norm(sub(ha["receiver"]["normal"], native_vector.(hb["receiver"]["normal"]))) < 1.0e-9

fixture = System.fetch_env!("EARLINE_CR190_FIXTURE") |> File.read!() |> Jason.decode!()

lookup = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  %{token: token, owner: CoStewardingProfile.active(token).owner_id}
end

b = lookup.(fixture["b"])
a = lookup.(fixture["a"])
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
saved = Enum.map([b, a], row)
things = Map.new(AtRestScene.read().things, &{&1.id, &1})
holding = "personal"
pointing = AtRestBodilySection.read().pointing
nil = pointing["tenthSeamMount"]

square_reads =
  for side <- ~w(B A) do
    crossing = ProjectioningManifold.crossing_regard(things["projectioning-crossing"], side)

    for {id, diagonal} <- crossing.diagonals do
      true = abs(diagonal.unit_diagonal - :math.sqrt(2)) < 1.0e-12
      [here, over_across] = diagonal.halves
      true = abs(here.extent - over_across.extent) < 1.0e-12
      true = abs(diagonal.chord - here.extent - over_across.extent) < 1.0e-12
      {id, diagonal.chord, here.extent}
    end
  end

[across_square, here_square] = square_reads

for {{id, ch, h}, {id, ch_a, h_a}} <- Enum.zip(across_square, here_square) do
  true = abs(ch - ch_a) < 1.0e-12 and abs(h - h_a) < 1.0e-12
end

owners =
  for {profile, peer} <- [{b, a}, {a, b}] do
    {:ok, standing} = Grounding.read(profile.token)
    cards = standing["cardMotor"]
    expected = [standing["scope"], standing["revision"], cards["sequence"]]

    read = fn chart ->
      ContinuityProduction.source_line(cards, holding, chart, profile.token, expected)
    end

    lb = read.("B")
    la = read.("A")
    ^lb = read.("B")
    nil = ContinuityProduction.source_line(cards, holding, "B", peer.token, expected)
    false = is_nil(lb.surfacing)
    true = lb.surfacing.marks == la.surfacing.marks
    %{binding: nil, segment_addresses: nil} = lb.regarding.e14
    %{opposite_receiver: nil, lock_receipt: nil, midpoint_distance: midpoint} = lb.crossing
    true = abs(midpoint - 1.3) < 1.0e-12

    reference = SituatedCamera.tamping_reference(cards, things, holding)
    square = SituatedCamera.tamping_comparison(reference, "square", "A")
    {:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
    {:error, beyond} = SituatedCamera.tamping_step(reference, "tamp", "away")
    {:error, ^beyond} = SituatedCamera.tamping_step(reference, "square", "toward")

    {:error, ^beyond} =
      SituatedCamera.tamping_step(%{reference | out_is_away: false}, "square", "away")

    tb = SituatedCamera.tamping_comparison(reference, "tamp", "B")
    ta = SituatedCamera.tamping_comparison(reference, "tamp", "A")
    true = abs(ta.interval.extent - 1) < 1.0e-12
    true = norm(sub(ta.axis, native_vector.(tb.axis))) < 1.0e-12
    true = norm(sub(ta.center, CardRelationings.native_point(tb.center, "B"))) < 1.0e-12
    true = CardRelationings.point(ta.held_here, "B") == tb.held_here
    true = ta.pointingable == tb.pointingable
    nil = ta.joint
    nil = tb.joint
    %{inside: true, parameter: eye_t, point: eye_hit} = ta.regarding.proposed_plane
    %{inside: true, parameter: light_t, point: light_hit} = ta.projectioning.proposed_plane
    true = eye_t > 0 and light_t > 0 and norm(sub(eye_hit, light_hit)) > 0

    {:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
    ^square = SituatedCamera.tamping_comparison(reference, "square", "A")

    %{
      authored_term: lb.authored_revision,
      exact_return: lb.exact_return,
      marks: length(lb.surfacing.marks),
      tamping: %{
        held_here: ta.held_here,
        from_a: ta.interval.from,
        toward_a: ta.interval.toward,
        axis_a: ta.axis,
        axis_b: tb.axis,
        eye: ta.regarding,
        light: ta.projectioning,
        joint: ta.joint
      }
    }
  end

^saved = Enum.map([b, a], row)

evidence = %{
  archived_hands: hands,
  grip_spacing: norm(sub(h1, h3)),
  authenticated_owners: owners,
  head_a_portable_identity: matched["owner_bound_snapshot_sha256"],
  square_diagonals_a: Enum.map(here_square, &Tuple.to_list/1),
  acquired_rows_unchanged: 2
}

if path = System.get_env("EARLINE_CR193_EVIDENCE"),
  do: File.write!(path, [Jason.encode_to_iodata!(evidence, pretty: true), "\n"])

IO.inspect(evidence, label: "CR-193 Tail B", limit: :infinity)
