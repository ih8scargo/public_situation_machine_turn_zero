alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestBodilySection,
  AtRestConjoint,
  AtRestScene,
  BarLettering,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CollarRegistration,
  ContinuityProduction,
  EmbodiedRegarding,
  HelicalNext,
  InscriptionResolution,
  NinthPerch,
  ProjectioningManifold,
  ResoundingReadiness,
  ResponsiveApproach,
  TerminalBearinging,
  TheatreStanding,
  TraversalingPurchase,
  TwoZeroLocalities
}

alias PublicSituationMachineTurnZero.Floatationing.Diorama
alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = database
^database = System.fetch_env!("PSM_TEST_DATABASE")
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(revision)
"a2e851060f902dd8b09001943b49eb85d3ce62e4" = build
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

fixture = System.fetch_env!("EARLINE_CR190_FIXTURE") |> File.read!() |> Jason.decode!()
prior_fixture = System.fetch_env!("EARLINE_CR130_FIXTURE") |> File.read!() |> Jason.decode!()

lookup = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  %{token: token, owner: CoStewardingProfile.active(token).owner_id}
end

b = lookup.(fixture["b"])
a = lookup.(fixture["a"])
prior_owner = lookup.(prior_fixture["teacher"])
visitor = lookup.(prior_fixture["visitor"])
profiles = [b, a, prior_owner, visitor]
4 = length(Enum.uniq_by(profiles, & &1.owner))
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
saved = Enum.map(profiles, row)
holding = "personal"
native = fn p -> Grounding.diorama_standing(p.token).cards end
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
helix = HelicalNext.reference()

v = fn vector, side ->
  sub(CardRelationings.point(vector, side), CardRelationings.point([0, 0, 0], side))
end

inverse = fn point, chart -> CardRelationings.native_point(point, chart) end
equal = fn a, b -> norm(sub(a, b)) < 1.0e-9 end
normal = fn [p, q, _, s | _] -> unit(cross(sub(q, p), sub(s, p))) end

line_owners =
  for {profile, other} <- [{b, a}, {a, b}] do
    cards = native.(profile)
    %{"index" => 1} = turn = TheatreStanding.current_turn(cards)
    receipt = turn["reciprocalSuccession"]
    {:ok, state} = Grounding.read(profile.token)
    rev = [state["scope"], state["revision"], cards["sequence"]]

    read = fn chart ->
      ContinuityProduction.source_line(cards, holding, chart, profile.token, rev)
    end

    lb = read.("B")
    la = read.("A")
    ^lb = read.("B")
    true = lb.exact_return == la.exact_return and lb.surfacing.marks == la.surfacing.marks
    nil = ContinuityProduction.source_line(cards, holding, "B", other.token, rev)

    {:ok, _, descriptor} =
      Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

    true = descriptor["revision"] == lb.file.revision
    true = lb.authored_revision == receipt["revision"]
    false = ResoundingReadiness.twist(cards).applied

    %{qualified_resounding: nil, operative_tone: nil, observationing_bell: nil, retained: [_]} =
      ResoundingReadiness.cupping(cards, 1)

    room = hd(BarLettering.roomings())

    sources_by_chart =
      for side <- ~w(B A) do
        origin = CardMotor.originating_bar(cards, side, nil)

        for name <- ~w(W M) do
          {:ok, glyph} = BarLettering.read(cards, origin, name, room)
          nil = glyph.material_deformation
          true = glyph.geometry.inverse_residual < 1.0e-12

          %{
            letter: name,
            source: glyph.definition.source,
            ordered: glyph.geometry.ordered_source,
            transported: glyph.geometry.transported
          }
        end
      end

    [there, here] = sources_by_chart

    for {there_glyph, here_glyph} <- Enum.zip(there, here) do
      true = Map.delete(there_glyph, :transported) == Map.delete(here_glyph, :transported)

      for {pb, pa} <-
            Enum.zip(Enum.concat(there_glyph.transported), Enum.concat(here_glyph.transported)) do
        true = equal.(inverse.(pb, "B"), pa)
      end
    end

    %{
      exact_return: lb.exact_return,
      inverse_residual: lb.inverse_residual,
      w_m: %{a: here, b: there}
    }
  end

cards = native.(prior_owner)
[older, current] = turns = cards["traversaling_purchase"]["turns"]
%{"index" => 1} = older
%{"index" => 2} = current
%{previous: %{tail: pin}, pin: pin, purchase_from: pin} = AcquiredTail.read(cards, "A")
recurrence = TerminalBearinging.read(cards)

%{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil, landing_receipt: nil} =
  recurrence

previous_receipt = older["reciprocalSuccession"]
next_receipt = current["reciprocalSuccession"]
true = previous_receipt["needles"]["toward"] == next_receipt["needles"]["from"]

digest = fn term ->
  :crypto.hash(:sha256, :erlang.term_to_binary(term, [:deterministic]))
  |> Base.encode16(case: :lower)
end

prior_row = row.(prior_owner)

paired_identity = %{
  owner_bound_row_sha256: digest.({prior_owner.owner, prior_row.revision, prior_row.standing}),
  holding: holding,
  occurrences:
    for turn <- turns do
      receipt = turn["reciprocalSuccession"]
      origin = AuthoredOrigin.for_material(cards, receipt["material"])
      true = origin["authoredRevision"] == receipt["revision"]
      %{"descriptor" => file, "folderPath" => path, "holding" => ^holding} = origin

      {:ok, _, resolved} =
        Grounding.ordinary_resources(prior_owner.token, holding, path, file["id"], 0,
          revision: file["revision"]
        )

      true = Map.take(file, ~w(id revision source)) == Map.take(resolved, ~w(id revision source))

      %{
        file: Map.take(file, ~w(id revision source)),
        folder: path,
        term: receipt["revision"],
        turn: turn["index"],
        aperture: turn["aperture"],
        address: turn["address"],
        material: receipt["material"],
        road: receipt["road"]["registration"],
        receipt_sha256: digest.(receipt)
      }
    end
}

nil = TerminalBearinging.between("unrelated", older, current)
nil = TerminalBearinging.read(native.(visitor))

%{
  retained: [%{turn: 1}, %{turn: 2}],
  qualified_resounding: nil,
  operative_tone: nil,
  observationing_bell: nil
} = ResoundingReadiness.cupping(cards, 2)

%{retained: []} = ResoundingReadiness.cupping(cards, 1)
frames = recurrence.charts

for axis <- ~w(terminal_basis head_basis)a do
  true =
    Enum.zip(frames["A"][axis], frames["B"][axis])
    |> Enum.all?(fn {pa, pb} -> equal.(v.(pa, "B"), pb) end)
end

true = frames["A"].return_residual < 1.0e-9 and frames["B"].return_residual < 1.0e-9

collars =
  for turn <- turns do
    [cb, ca] = for side <- ~w(B A), do: CollarRegistration.acquired(turns, turn, side)
    names = ~w(xtToXt xtTowardYt ytTowardYt ytToXt)

    for name <- names do
      [from, toward] = ca[name]
      [b_from, b_toward] = cb[name]
      true = equal.(inverse.(b_from, "B"), from)
      true = equal.(inverse.(b_toward, "B"), toward)
      true = equal.(v.(sub(toward, from), "B"), sub(b_toward, b_from))
    end

    true = Enum.reverse(ca["xtTowardYt"]) == ca["ytToXt"]
    true = Enum.reverse(ca["crossing"]["twoTowardThree"]) == ca["crossing"]["threeTowardTwo"]
    a_cloth = ca["cupToCollar"]
    b_cloth = cb["cupToCollar"]
    4 = length(a_cloth["purchases"])
    true = a_cloth["inverseResidual"] < 1.0e-9
    true = b_cloth["inverseResidual"] < 1.0e-9

    for key <- ~w(purchases transported recovered) do
      true =
        Enum.zip(a_cloth[key], b_cloth[key])
        |> Enum.all?(fn {pa, pb} -> equal.(pa, inverse.(pb, "B")) end)
    end

    nil = ca["valve"]["matchedAttachment"]

    %{
      turn: turn["index"],
      opened_from: ca["openedAt"],
      legs: Map.take(ca, names),
      pinning: ca["pinning"],
      cloth: a_cloth,
      valve: ca["valve"]["nativeThrough"]
    }
  end

[fold_b, fold_a] = for side <- ~w(B A), do: CollarRegistration.sail_cloth(side)
nil = fold_a.mounted_screen
nil = fold_b.mounted_screen
true = equal.(v.(fold_a.normal, "B"), fold_b.normal)

gallery =
  for side <- ~w(B A) do
    context =
      BoundedStageOne.context(
        build,
        scene.geometry_revision,
        prior_owner.owner,
        %{turn: 2},
        cards
      )

    groundward = %{folder: nil, file: nil, acquired_file: nil}

    result =
      AtRestConjoint.read(cards, sources, side, groundward, helix, context).tupleship.groundward_gallery

    8 = length(result.wedgings)
    nil = result.hips.measured_difference
    true = abs(result.hips.prepared.difference - 0.05) < 1.0e-9

    %{
      slices: slices,
      post: [foot | _],
      post_axis: axis,
      fifth_drop_residual: drop,
      mounted_receiver: nil
    } = result.projection

    [0, 3] = Enum.map(slices, & &1.index)
    [0, 36] = Enum.map(slices, & &1.angle)

    rows =
      for slice <- slices do
        n = normal.(slice.section)
        true = abs(dot(sub(foot, hd(slice.section)), n)) < 1.0e-9
        true = abs(dot(axis, n)) < 1.0e-9
        [from, toward] = slice.sight

        cut =
          ProjectioningManifold.incidence(Enum.take(slice.section, 4), from, sub(toward, from))

        %{
          index: slice.index,
          angle: slice.angle,
          normal: n,
          sight: slice.sight,
          sight_incidence: cut,
          post_section: slice.post_section
        }
      end

    %{chart: side, post: foot, axis: axis, drop: drop, rows: rows}
  end

[gb, ga] = gallery
true = equal.(v.(ga.axis, "B"), gb.axis)
true = equal.(ga.post, inverse.(gb.post, "B"))

doors =
  for door <- ResponsiveApproach.doors(%{locality: nil}) do
    [from, toward] = [door["first"], door["threshold"]]
    face = Enum.take(door["points"], 4)
    hit = ProjectioningManifold.incidence(face, from, sub(toward, from))
    reverse = ProjectioningManifold.incidence(face, toward, sub(from, toward))
    true = abs(hit.parameter + reverse.parameter - 1) < 1.0e-9
    true = equal.(hit.point, reverse.point)
    %{id: door["id"], bearing: door["bearing"], parameter: hit.parameter, inside: hit.inside}
  end

8 = length(doors)
8 = length(Enum.uniq_by(doors, & &1.bearing))

bunting = InscriptionResolution.model()
25 = length(bunting["letters"])
"THEPUBLICSITUATIONMACHINE" = Enum.map_join(bunting["letters"], & &1["letter"])
225 = Enum.sum(Enum.map(bunting["letters"], &length(&1["samples"])))
nil = bunting["twist"]["angle"]
nil = bunting["twist"]["handedness"]
false = bunting["geometry"]["spatial_closure"]
world = Diorama.build()
[15, 3, 0] = Enum.at(world.bunting.stations, 12)["point"]
[18, 0, 0] = Enum.at(world.bunting.stations, 17)["point"]

{body_json, 0} =
  System.cmd("git", [
    "show",
    "e4131b805e4a64642c4e7734697cf418113f96ee:docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  ])

archive = Jason.decode!(body_json)

lower =
  for side <- ~w(L R) do
    points = Enum.map(~w(hip knee ankle toe), &archive["landmarks"][side <> &1])
    lengths = Enum.zip_with(points, tl(points), fn a, b -> norm(sub(b, a)) end)
    [0.52, 0.57, 0.139463256810] = Enum.map(lengths, &Float.round(&1, 12))
    true = Enum.all?(points, fn p -> equal.(p, inverse.(CardRelationings.point(p, "B"), "B")) end)
    true = abs(Enum.at(List.last(points), 1) - 0.21) < 1.0e-9
    %{office: side, points: points, lengths: lengths, toe_height: 0.21}
  end

body =
  EmbodiedRegarding.appointed(
    TraversalingPurchase.medium(),
    TwoZeroLocalities.read("origins", "B", cards),
    NinthPerch.read(),
    "B"
  )

feet = AtRestBodilySection.read().feet
true = Enum.all?(feet, &is_nil(&1.contact))
^saved = Enum.map(profiles, row)

evidence = %{
  served_build: build,
  owners: line_owners,
  xt: %{prior_tail_to_pin: pin, transfer: recurrence, paired_identity: paired_identity},
  collars: collars,
  bellows: gallery,
  doors: doors,
  bunting: %{letters: 25, samples: 225, twist: nil},
  archived_lower_body: lower,
  body_screen: body.body.to_screen,
  glass: body.glass,
  unchanged_rows: 4
}

if path = System.get_env("EARLINE_CR194_EVIDENCE"),
  do: File.write!(path, [Jason.encode_to_iodata!(evidence, pretty: true), "\n"])

IO.puts(
  "CR-194 Tail B · four exact saved rows · B-first Cup, XT, Bellows, Bunting and lower-body checks passed"
)
