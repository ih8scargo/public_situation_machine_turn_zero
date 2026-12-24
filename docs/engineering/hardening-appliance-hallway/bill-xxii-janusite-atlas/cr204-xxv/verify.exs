alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob, AtRestObservationaryNetting, AtRestRestep, AtRestScene, CardRelationings,
  ClaspedSections, Computatorium, ProjectioningManifold, TraversalingPurchase
}
alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_cr201_cr202_" <> _ = database
scratch = System.fetch_env!("XXV_CR204_FIXTURE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
Application.put_env(:public_situation_machine_turn_zero, :private_machine, database: database)
Code.compile_file("lib/public_situation_machine_turn_zero/architecture/at_rest_embodied_cob.ex")
{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)
^database = Repo.config()[:database]
near = fn a, b -> true = abs(a - b) < 1.0e-9 end
same = fn a, b -> near.(norm(sub(a,b)),0) end

fixture = Path.join(scratch,"browser-fixture.json") |> File.read!() |> Jason.decode!()
"41d0ab63e94fcb0298da8241613aea6857cec0e9" = fixture["build"]

owners =
  Map.new(~w(a b),fn side ->
    {:ok, token} = CoStewardingProfile.authenticate(fixture[side], "synthetic-private-passphrase")
    {side,%{token: token,id: CoStewardingProfile.active(token).owner_id}}
  end)

true = owners["a"].id != owners["b"].id
rows = fn -> Enum.map(~w(a b), &Repo.get!(Standing, owners[&1].id, log: false)) end
before = rows.()
cards = fn owner -> Grounding.diorama_standing(owner.token).cards end
exchange = fn owner, action, fields ->
  {:ok, current} = Grounding.read(owner.token)
  Grounding.harbor_exchange(owner.token, "personal",
    [current["scope"], current["revision"], current["cardMotor"]["sequence"]],
    action, Map.put(fields,"purpose","harbor-regard"))
end

things = Map.new(AtRestScene.read().things, &{&1.id,&1})
ground_record = "priv/grounding/twentieth/lawful-relationings.json" |> File.read!() |> Jason.decode!()
ground = Enum.find(ground_record["squares"], &(&1["id"] == "grounded-HERE"))
[g0,g1,g2,g3,g0] = ground["boundary"]
for {p,q} <- [{g0,g1},{g1,g2},{g2,g3},{g3,g0}], do: near.(norm(sub(q,p)),4)

wrist_test = fn first_bearing, pivot, chart, degrees ->
  sign = &CardRelationings.point(&1,chart)
  # An orthogonal rotation axis supplies an exact prescribed bend without moving the start.
  axis = unit(cross(first_bearing,[0,1,0]))
  out_native =
    RoomRibbon.rotate(first_bearing,axis,degrees*:math.pi()/180)
  retract = sub(pivot,scale(first_bearing,1.5))
  tip = add(pivot,scale(out_native,1.5))
  chord = norm(sub(tip,retract))
  near.(norm(sub(pivot,retract)),1.5)
  near.(norm(sub(tip,pivot)),1.5)
  near.(chord,3*:math.cos(degrees*:math.pi()/360))
  for point <- [retract,pivot,tip], do: same.(CardRelationings.native_point(sign.(point),chart),point)
  %{here_half: 1.5, reserved_projectioning_half: 1.5, bend: degrees, developed: 3.0, chord: chord,
    from: sign.(retract), table_division: sign.(pivot), toward: sign.(tip), incoming: sub(sign.(pivot),sign.(retract)),
    outgoing: sub(sign.(tip),sign.(pivot))}
end

read_direction = fn side, degrees ->
  other = if side == "a", do: "b", else: "a"
  owner = owners[side]
  packet = %{"invitation" => fixture["openings"][side]["invitation"]}
  {:ok, %{receipt: receipt, hailingReceived: true, outcome: "returned"}} = exchange.(owner,"metadata",packet)
  {:error, :unauthorized_pathway} = exchange.(owners[other],"metadata",packet)
  local_cards = cards.(owner)
  restep = AtRestRestep.read(local_cards,"personal",nil)
  1 = restep.acquired.turn
  held = AtRestObservationaryNetting.reference(things["projectioning-crossing"],"field-side")

  for chart <- ~w(A B), into: %{} do
    sign = &CardRelationings.point(&1,chart)
    native = &CardRelationings.native_point(&1,chart)
    center = receipt.projected_hailing.charts[chart].own_two
    request = Map.merge(packet,%{"center" => center,"chart" => chart,"registration" => receipt.registration})
    {:ok,%{stage: stage}} = exchange.(owner,"stage-center",request)
    {:error,:unauthorized_pathway} = exchange.(owners[other],"stage-center",request)
    {:error,:unauthorized_pathway} = exchange.(owner,"stage-center",Map.put(request,"term","stale-comparison"))
    {:error,:unauthorized_pathway} = exchange.(owner,"stage-center",Map.put(request,"chart","unregistered"))
    {:error,:unauthorized_pathway} = exchange.(owner,"stage-center",Map.put(request,"center",[0,0,0]))
    true = stage.direction.from != stage.direction.toward
    true = stage.supplying_here.grounding != stage.receiving_here.grounding
    nil = stage.acquisition
    clip = AtRestEmbodiedCob.harbor_clip(stage,"center")
    tip_in = AtRestEmbodiedCob.harbor_clip(stage,"toward-here")
    tip_out = AtRestEmbodiedCob.harbor_clip(stage,"out")
    false = clip.visual.center_finite.finite
    true = tip_in.registration == receipt.registration and tip_out.registration == receipt.registration
    same.(tip_in.clip.returned,center)
    same.(tip_out.clip.returned,center)
    [u,v,n] = clip.surface.basis
    origin = sign.(ground["center"])
    d = sub(origin,center)
    projected = [dot(d,u),dot(d,v),dot(d,n)]
    preview = AtRestObservationaryNetting.preview(local_cards,restep,held,chart,"center",0)
    reverse = AtRestObservationaryNetting.preview(local_cards,restep,held,chart,"center",0,"reverse")
    curve = preview.cornering.bend
    true = Enum.all?(curve.cuts, &(not &1.finite))
    Enum.zip(curve.path,Enum.reverse(reverse.cornering.bend.path)) |> Enum.each(fn {p,q} -> same.(p,q) end)
    pret = preview.table
    [_,_,_]=pret.bearing
    edge = Enum.map([-1,1],&add(pret.center,scale(pret.bearing,&1*pret.radius)))
    edge_gap = Enum.map(edge,&dot(sub(&1,center),n))
    up_in_chart = sub(sign.([0,1,0]),sign.([0,0,0]))
    horizontal_normal = sub(n,scale(up_in_chart,dot(n,up_in_chart)))
    edge_offset = dot(sub(pret.center,center),n)/norm(horizontal_normal)
    closest = sub(pret.center,scale(unit(horizontal_normal),edge_offset))
    across_rim = unit(cross(up_in_chart,horizontal_normal))
    reach = :math.sqrt(pret.radius*pret.radius-edge_offset*edge_offset)
    rim = for sense <- [-1,1] do
      point = add(closest,scale(across_rim,sense*reach))
      delta = sub(point,center)
      near.(dot(delta,n),0)
      near.(norm(sub(point,pret.center)),pret.radius)
      uv = [dot(delta,u),dot(delta,v)]
      %{point: point, local_uv_from_center: uv, in_opening: Enum.all?(uv,&(abs(&1) <= 2))}
    end
    table = native.(clip.wrist_trial.division)
    native_from = native.(clip.wrist_trial.native_here.from)
    incoming = unit(sub(table,native_from))
    trial = wrist_test.(incoming,table,chart,degrees)
    up_bend = :math.acos(dot(incoming,[0,1,0]))*180/:math.pi()
    upstanding = wrist_test.(incoming,table,chart,up_bend)
    local_wrist = AtRestEmbodiedCob.read(things,restep,%{"target"=>"cob","chart"=>chart,
      "side"=>if(side=="a",do: "left",else: "right"),"pose"=>"filed","pivot"=>0})
    nil = local_wrist.sleeve.radius
    nil = local_wrist.wrist.sleeve_clearance
    {chart,%{groundward_here_here: origin, groundward_corners: Enum.map(ground["boundary"],sign),
      retained_elevated_here: stage.receiving_here.center, owner_origins_distinct: true,
      toward_opening: center, opening_corners: clip.surface.corners,
      over_across: sub(center,origin), span: norm(d), groundward_in_opening_basis: projected,
      distances_to_tip_center_out: Enum.map([tip_in.clip.tip,center,tip_out.clip.tip],&norm(sub(&1,origin))),
      local_cob: local_wrist.target.point, local_table: clip.wrist_trial.division, local_sacral: local_wrist.body.sacral,
      accepted_return_readable: true, stage_finite_six_parameter: stage.six.cut.hit.parameter, turn: stage.turn,
      directed_issuer_term: :retained, glimpse_extent: [tip_out.clip.signed_extent,0.0,tip_in.clip.signed_extent],
      monitor_miss: clip.visual.center_finite, actual_native_here_to_table: clip.wrist_trial.native_here.developed,
      native_optical_beyond_table: clip.wrist_trial.optical_beyond_table.developed,
      prepared_table_edge_candidates: edge, signed_edge_gaps_to_opening: edge_gap, finite_prepared_rim_intersections: rim, table_source: pret.source,
      reference_arc: %{as: "retained prepared locked-curve read",source: curve.source, held: curve.held,
        from: hd(curve.path), toward: List.last(curve.path), developed: curve.developed,chord: curve.chord,
        inverse: curve.inverse, stock_contact: false},
      acquired_course: %{turn: restep.acquired.turn, mark_prefix: preview.cornering.marks[:acquired_interval],
        registered_road: not is_nil(stage.path.road), same_source_mapping_to_prepared_curve: nil},
      wrist_trial: trial, upstanding_trial: upstanding, native_wrist_pose: local_wrist.wrist.from, finite_sleeve_radius: nil}}
  end
end

direction = fn side ->
  owner=owners[side]
  packet=%{"invitation"=>fixture["openings"][side]["invitation"]}
  {:ok,%{receipt: receipt}}=exchange.(owner,"metadata",packet)
  {:ok,%{stage: stage}}=exchange.(owner,"stage-center",Map.merge(packet,%{
    "center"=>receipt.projected_hailing.charts["A"].own_two,"chart"=>"A","registration"=>receipt.registration}))
  {stage.direction.from,stage.direction.toward}
end
{a_from,a_to} = direction.("a")
{^a_to,^a_from} = direction.("b")
a = read_direction.("a",0)
b = read_direction.("b",0)
initial = %{"a"=>a,"b"=>b}
changed_a = %{initial | "a" => read_direction.("a",9)}
^b = changed_a["b"]
changed_b = %{initial | "b" => read_direction.("b",-9)}
^a = changed_b["a"]
transport_and_stable = fn rows, changed ->
  for side <- ~w(a b) do
    a = rows[side]["A"]
    b = rows[side]["B"]
    same.(CardRelationings.native_point(b.groundward_here_here,"B"),a.groundward_here_here)
    same.(CardRelationings.native_point(b.toward_opening,"B"),a.toward_opening)
    for {p,q} <- Enum.zip(a.opening_corners,b.opening_corners), do: same.(CardRelationings.native_point(q,"B"),p)
    for k <- [:groundward_here_here,:retained_elevated_here,:toward_opening,:opening_corners,:local_table,:native_wrist_pose] do
      true = a[k] == changed[side]["A"][k]
      true = b[k] == changed[side]["B"][k]
    end
  end
end
transport_and_stable.(initial,changed_a)
transport_and_stable.(initial,changed_b)
^a = read_direction.("a",0)
^b = read_direction.("b",0)
^before = rows.()

File.write!(System.fetch_env!("XXV_EVIDENCE"),Jason.encode!(%{
  exact_build: fixture["build"], reciprocal_owner_direction: true, native_rows_exact: true,
  read_only_refusals: ["wrong owner", "stale TERM", "unregistered chart", "wrong center"],
  entering: initial, a_changes_b_fixed: changed_a, b_changes_a_fixed: changed_b, exact_return: true,
  dollop_registration: nil, dual_mount: nil, ordinary_paired_wrist_consumer: nil
},pretty: true))
