alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGroundwardIncidence,
  AtRestLetterClosure,
  AtRestScene,
  AuthoredMarkAddresses,
  BarLettering,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ContinuityProduction,
  InscriptionResolution,
  ProjectioningManifold,
  SameMaterialSource
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_cr201_cr202_" <> _ = database
source = System.fetch_env!("XXV_SOURCE")
fixture_dir = System.fetch_env!("XXV_FIXTURE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(fixture_dir, "cabinet"))
Application.put_env(:public_situation_machine_turn_zero, :private_machine, database: database)

for module <-
      ~w(at_rest_embodied_cob re_seating_through_six at_rest_groundward_incidence at_rest_letter_closure) do
  Code.compile_file(
    Path.join(source, "lib/public_situation_machine_turn_zero/architecture/#{module}.ex")
  )
end

{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)
^database = Repo.config()[:database]
read_json = fn path -> path |> File.read!() |> Jason.decode!() end
near = fn a, b -> true = abs(a - b) < 1.0e-9 end
round_trip = fn a, b -> norm(sub(a, b)) end

fixture = read_json.(Path.join(fixture_dir, "browser-fixture.json"))

owners =
  Map.new(~w(b a), fn side ->
    {:ok, token} = CoStewardingProfile.authenticate(fixture[side], "synthetic-private-passphrase")
    {side, %{token: token, id: CoStewardingProfile.active(token).owner_id}}
  end)

true = owners["b"].id != owners["a"].id
rows = fn -> Enum.map(~w(b a), &Repo.get!(Standing, owners[&1].id, log: false)) end
before = rows.()

published =
  read_json.(
    Path.join(
      source,
      "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr205/evidence.json"
    )
  )

served =
  read_json.(
    Path.join(
      source,
      "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr206/evidence.json"
    )
  )

ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
letters = InscriptionResolution.letters()
25 = length(letters)
last_samples = List.last(letters)["samples"]
[penultimate, terminal] = Enum.take(last_samples, -2)
roomings = BarLettering.roomings()
8 = length(roomings)

observed =
  for side <- ~w(b a), chart <- ~w(B A), into: %{} do
    owner = owners[side]
    other = owners[if(side == "a", do: "b", else: "a")]
    cards = Grounding.diorama_standing(owner.token).cards
    {:ok, current} = Grounding.read(owner.token)

    filed_grant = fn sender ->
      {:ok, standing} = Grounding.read(sender.token)

      Grounding.harbor_exchange(
        sender.token,
        "personal",
        [standing["scope"], standing["revision"], standing["cardMotor"]["sequence"]],
        "metadata",
        %{"invitation" => fixture["openings"][side]["invitation"], "purpose" => "harbor-regard"}
      )
    end

    {:error, :unauthorized_pathway} = filed_grant.(owner)
    {:error, :unauthorized_pathway} = filed_grant.(other)
    line = ContinuityProduction.source_line(cards, "personal", chart, owner.token, nil)
    1 = line.turn
    context = %{holding: "personal", owner: owner.token}
    nil = line.regarding.e14.binding
    nil = line.e_appointment.ordered_lines
    nil = ContinuityProduction.source_line(cards, "personal", chart, other.token, nil)

    sign = &CardRelationings.point(&1, chart)
    invert = &CardRelationings.native_point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    geometry = published["geometry"][chart]["far"]
    [a, b, _, d] = corners = geometry["corners"]
    center = geometry["center"]
    u = unit(sub(b, a))
    v = unit(sub(d, a))
    normal = cross(u, v)
    sweep = served["geometry"][chart]["angleSweep"]
    axis = scale(sub(List.last(sweep)["toward"], center), 0.5)
    near.(norm(axis), 1)

    clip = %{
      chart: chart,
      registration: :redacted_surface,
      grounded: %{
        center: sign.(ground["center"]),
        corners: Enum.map(Enum.take(ground["boundary"], 4), sign)
      },
      surface: %{
        center: center,
        corners: corners,
        basis: [u, v, normal],
        source: "Gobbs CR-205 redacted signed surface"
      },
      clip: %{axis: axis, finite_limit: 2.0}
    }

    room = hd(roomings)
    got = AtRestLetterClosure.read(cards, context, clip, room, "spatial", %{})
    trial = got.trial
    1 = got.turn
    nil = trial.binding
    nil = got.e.receipt
    nil = got.e.station_binding
    nil = got.e.head_of_string
    nil = got.law.ordered_signed_measure
    true = got.lexical.exact_complement
    17 = got.lexical.reserve.lexical_address
    nil = got.lexical.reserve.signed_metric_interval
    nil = got.u17.mount
    nil = got.cord.paid_out_balance
    near.(got.cob_out.extent, 0.01)

    false =
      AtRestLetterClosure.read(cards, context, clip, room, "spatial", %{
        "line_term" => "unrelated"
      })

    false = AtRestLetterClosure.read(cards, context, clip, room, "spatial", %{"wedge" => 1.01})

    {:error, :unregistered_letter_or_rooming} =
      AtRestLetterClosure.read(cards, context, clip, "unregistered", "spatial", %{})

    near.(trial.separation, 4.727843060461)
    near.(round_trip.(trial.e25, sign.(terminal["point"])), 0)
    near.(round_trip.(trial.post_center, add(trial.e25, trial.reciprocal_delta)), 0)
    near.(round_trip.(trial.e25, add(trial.post_center, trial.delta)), 0)
    [post | bars] = got.e.paths
    direction = fn [p, q] -> sub(q, p) end
    Enum.each(bars, fn bar -> near.(dot(direction.(post), direction.(bar)), 0) end)
    here = clip.grounded.center
    reverse_here = sub(here, trial.e25)
    near.(round_trip.(here, add(trial.e25, reverse_here)), 0)
    near.(round_trip.(trial.e25, sub(here, reverse_here)), 0)

    edge_dist = fn point, x, y ->
      axis = sub(y, x)
      t = dot(sub(point, x), axis) / dot(axis, axis)
      norm(sub(point, add(x, scale(axis, max(0, min(1, t))))))
    end

    post_miss = edge_dist.(trial.e25, hd(post), List.last(post))
    true = post_miss > 0
    [fixed_from, fixed_to] = Enum.map(Computatorium.reference().bar, sign)
    fixed_axis = unit(sub(fixed_to, fixed_from))
    fixed_radius = fn p -> norm(cross(sub(p, fixed_from), fixed_axis)) end
    radius_e14 = fixed_radius.(trial.post_center)
    radius_e25 = fixed_radius.(trial.e25)
    true = abs(radius_e14 - radius_e25) > 1.0e-9

    controls =
      for corner <- 0..15 do
        selected_room = Enum.at(roomings, rem(corner, 8))

        common = %{
          "rooming" => selected_room,
          "corner" => corner,
          "e_source" => "inscription-letter-25"
        }

        spatial =
          AtRestGroundwardIncidence.read(clip, crossing, Map.put(common, "e_view", "spatial"))

        face =
          AtRestGroundwardIncidence.read(clip, crossing, Map.put(common, "e_view", "face-on"))

        true = spatial.e.paths == face.e.paths and spatial.e.frame_origin == face.e.frame_origin
        p = AtRestLetterClosure.read(cards, context, clip, selected_room, "spatial", %{})
        q = AtRestLetterClosure.read(cards, context, clip, selected_room, "face-on", %{})
        true = p.e.paths == q.e.paths and p.e.source == q.e.source
        near.(round_trip.(spatial.gallery.table, sign.(invert.(spatial.gallery.table))), 0)

        %{
          corner: spatial.selected.address,
          near: spatial.selected.near.status,
          far: spatial.selected.far.status,
          rooming: spatial.gallery.id,
          table: spatial.gallery.table
        }
      end

    4 = Enum.count(controls, &(&1.near == "finite prospective cut"))
    0 = Enum.count(controls, &(&1.far == "finite prospective cut"))
    8 = controls |> Enum.uniq_by(& &1.rooming) |> length()

    wedge =
      for filed <- sweep do
        parameter = filed["fraction"]

        p =
          AtRestLetterClosure.read(cards, context, clip, room, "spatial", %{"wedge" => parameter})

        near.(round_trip.(filed["toward"], p.angle.toward), 0)
        true = filed["incidence"]["inside"] == p.angle.incidence.inside
        %{parameter: parameter, point: p.angle.toward, inside: p.angle.incidence.inside}
      end

    3 = Enum.count(wedge, & &1.inside)

    directions =
      for %{id: id, points: points} <- Computatorium.registration().inscriptions,
          id in ~w(xt-to-xt xt-toward-yt yt-toward-yt) do
        from = sign.(hd(points))
        toward = sign.(List.last(points))
        value = sub(toward, from)
        near.(round_trip.(from, sub(toward, value)), 0)

        %{
          id: id,
          from: from,
          toward: toward,
          forward: value,
          reverse: scale(value, -1),
          e25_to_from: norm(sub(from, trial.e25)),
          e25_to_toward: norm(sub(toward, trial.e25)),
          e25_to_finite_segment: edge_dist.(trial.e25, from, toward)
        }
      end

    3 = length(directions)
    edge = nil = ProjectioningManifold.incidence(corners, center, u)
    off = add(center, scale(u, 2.02))
    finite_miss = ProjectioningManifold.incidence(corners, here, sub(off, here))
    false = finite_miss.inside
    points = [trial.post_center, trial.e25, here | corners]
    inverses = Enum.map(points, &round_trip.(&1, sign.(invert.(&1))))
    near.(Enum.max(inverses), 0)
    {:ok, ^current} = Grounding.read(owner.token)

    {side <> chart,
     %{
       turn: line.turn,
       marks: length(line.marks),
       copied_grant: :unauthorized_pathway,
       inverse_max: Enum.max(inverses),
       e14: trial.post_center,
       e25: trial.e25,
       here: here,
       e25_to_e14: trial.reciprocal_delta,
       e25_to_here: reverse_here,
       separation: trial.separation,
       finite_post_miss: post_miss,
       fixed_bar_radii: [radius_e14, radius_e25],
       e25_terminal_sample_tangent: vector.(terminal["tangent"]),
       e25_last_finite_course: unit(vector.(sub(terminal["point"], penultimate["point"]))),
       cage_count: length(trial.cage_path),
       selected_directions: directions,
       edge_on: edge,
       finite_miss: finite_miss,
       controls: controls,
       wedge: wedge,
       u13_line: got.u13.line,
       u17_metric_interval: nil,
       signed_bar_bounds: nil,
       cord:
         Map.take(got.cord, [
           :developed,
           :chord,
           :retained_prefix,
           :filed_after_prefix,
           :paid_out_balance
         ]),
       five_offset_extent: got.cob_out.extent
     }}
  end

^before = rows.()

for side <- ~w(b a) do
  a = observed[side <> "A"]
  b = observed[side <> "B"]

  for {x, y} <- Enum.zip(a.controls, b.controls) do
    near.(round_trip.(CardRelationings.point(x.table, "B"), y.table), 0)
    true = {x.corner, x.rooming, x.near, x.far} == {y.corner, y.rooming, y.near, y.far}
  end

  for key <- [:e14, :e25, :here] do
    near.(round_trip.(CardRelationings.point(a[key], "B"), b[key]), 0)
  end
end

scope = %{"pocket" => "synthetic/pocket"}

source_ref = %{
  "descriptor" => %{"id" => "synthetic-file", "revision" => "r1"},
  "path" => ["test"]
}

marks = AuthoredMarkAddresses.revise("AB", nil, scope, source_ref)
[a, b] = marks["marks"]

nil =
  SameMaterialSource.reserve(Map.put(marks, "marks", [a, Map.put(b, "identity", a["identity"])]))

File.write!(
  System.fetch_env!("XXV_EVIDENCE"),
  Jason.encode!(
    %{
      executable: "54ff1314a19d0ac3d6aa37d383bda2d5bed6c777",
      unchanged_saved_rows: true,
      published_geometry_only: true,
      connected_oag: :unexecuted,
      duplicate_reserve_refused: true,
      both_owners_b_first: observed
    },
    pretty: true
  ) <> "\n"
)
