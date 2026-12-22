"""Independent finite section, reversible affine comparison and inspection record."""

import argparse
import json
from math import atan, atan2, degrees, dist, sqrt
from pathlib import Path

UP = (0, 1, 0)
EPS = 1e-10


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def times(v, s):
    return tuple(x * s for x in v)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return (y * k - z * j, z * i - x * k, x * j - y * i)


def unit(v):
    return times(v, 1 / sqrt(dot(v, v)))


def at_y(p, y):
    return (p[0], y, p[2])


def to_b(p):
    x, y, z = p
    return (x + 3, z + 5.02, .40 - y)


def direction_b(v):
    x, y, z = v
    return (x, z, -y)


def reverse_b(p):
    x, y, z = p
    return (x - 3, .40 - z, y - 5.02)


def rotate(v, turns):
    x, y, z = v
    # Exactly quarter-turn algebra preserves closure at a full revolution.
    return ((x, y, z), (z, y, -x), (-x, y, -z), (-z, y, x))[turns % 4]


def angle(a, b, axis):
    a = sub(a, times(axis, dot(a, axis)))
    b = sub(b, times(axis, dot(b, axis)))
    return degrees(atan2(dot(cross(a, b), axis), dot(a, b)))


def uv(point, corners):
    a, b, _, d = corners[:4]
    return tuple(dot(sub(point, a), e) / dot(e, e) for e in (sub(b, a), sub(d, a)))


def ray_face(origin, target, face):
    a, b, _, d = face[:4]
    normal = unit(cross(sub(b, a), sub(d, a)))
    ray = sub(target, origin)
    if abs(dot(normal, ray)) < EPS:
        return None
    t = dot(normal, sub(a, origin)) / dot(normal, ray)
    point = add(origin, times(ray, t))
    xy = uv(point, face)
    return dict(point=point, parameter=t, uv=xy,
                finite=all(0 <= n <= 1 for n in xy), signed_incidence=dot(normal, unit(ray)))


def ground_first(source):
    ground, roof = source["fixed_post"]
    datum = unit(sub(roof, ground))
    height = roof[1]
    table_y = source["table_datums"]["finished_table"][1]
    ring = source["coil"]["stations"]
    rows = []
    for index in (0, 2, 4, 6, 8, 10):
        station = ring[index]
        p = station["point"]
        spoke = sub(at_y(p, ground[1]), ground)
        under_center = at_y(ground, p[1])
        foot = at_y(p, ground[1])
        table = at_y(p, table_y)
        top = at_y(p, height)
        rows.append(dict(source=source["coil"]["source"], station=index, quarter=index // 2,
                         under_center=under_center, bend=p, intersection=foot, table=table,
                         post_top=top, plane_reference="perpendicular to the trial Post",
                         plane_at_table_normal=datum, radial=spoke, ext=dist(under_center, p),
                         signed_B=[to_b(q) for q in (under_center, p, foot, table, top)]))
    return dict(ground=ground, roof=roof, axis=datum, post_extent=dist(ground, roof),
                table_y=table_y, table_to_roof=height - table_y, surveyed_eight=source["world_eight"],
                trials=rows, mounted_extensions=None, full_height_ring_boundary=None)


def projection_first(source):
    # Frames 0 and 12 are explicitly chosen comparisons. Both filed sight rays
    # start at the same Eye. Their supporting-plane intersection is testable
    # without assuming a Ground-first Post or the position of its extension.
    slices = source["bellows"][:2]
    one, two = slices
    n, m = one["basis"][-1], two["basis"][-1]
    axis = unit(cross(n, m))
    if dot(axis, UP) < 0:
        axis = times(axis, -1)
    q, r = one["reference"], two["reference"]
    # At native y=0, solve the two independent plane equations in x/z.
    determinant = n[0] * m[2] - n[2] * m[0]
    da, db = dot(n, q), dot(m, r)
    post = ((da * m[2] - n[2] * db) / determinant, 0,
            (n[0] * db - da * m[0]) / determinant)
    eye = one["sight"][0]
    assert eye == two["sight"][0]
    five = source["prepared_five"]["A"]["fifth"]
    evidence = []
    for index, entry in enumerate(slices):
        section = entry["section"][:4]
        at_slice = at_y(post, entry["reference"][1])
        local = uv(at_slice, section)
        evidence.append(dict(office=("FOR HERE", "FOR THERE")[index],
                             source_entry=entry, post_point=at_slice, post_uv=local,
                             in_finite_section=all(0 <= value <= 1 for value in local),
                             eye_to_five_cut=ray_face(eye, five, section)))
    assert not any(row["in_finite_section"] for row in evidence)

    native = source["purchased"]
    tail, receiver = native["tail"], native["receiver"]
    purchase = angle(tail["direction"], receiver["toward"], receiver["axis"])
    signed_b = angle(*(direction_b(p) for p in
                       (tail["direction"], receiver["toward"], receiver["axis"])))
    assert abs(purchase - native["signed"]["A"]) < EPS
    assert abs(purchase - signed_b) < EPS
    return dict(slices=evidence, outward_paths=[s["sight"] for s in slices], post_axis=axis,
                post_ground=post, post_ground_b=to_b(post), perpendicular_plane=dict(origin=five, normal=axis),
                intersection_at_five_height=at_y(post, five[1]), prepared_five=five,
                post_to_prepared_five=sub(five, at_y(post, five[1])),
                sight_origins_coincident=True, represented_coincident_rays=False,
                mounted_FIVE=None, installed_post_frame=None,
                purchase=dict(A=purchase, B=signed_b,
                              reverse_A=angle(receiver["toward"], tail["direction"], receiver["axis"]),
                              prepared_five_to_filed_pivot=sub(receiver["pivot"], five), filed=native))


def offsets(source):
    origin = source["fixed_post"][0]
    start = source["coil"]["stations"][0]["point"]
    initial_offset = sub(source["body"]["sacral"], source["body"]["seat"])
    native_quarter_pitch = times(source["coil"]["next_pitch"], .25)
    wrong_origin = source["body"]["zero"]

    def forward(p, shift, pivot):
        return add(add(pivot, rotate(sub(p, pivot), 1)), shift)

    def reverse(p, shift, pivot):
        return add(pivot, rotate(sub(sub(p, shift), pivot), -1))

    models = {}
    for mode in ("zero", "native pitch control", "fixed translation", "co-rotating translation", "translate then rotate"):
        state = start
        record = []
        for k in range(1, 6):
            shift = {
                "zero": (0, 0, 0),
                "native pitch control": native_quarter_pitch,
                "fixed translation": initial_offset,
                "co-rotating translation": rotate(initial_offset, k - 1),
                "translate then rotate": rotate(initial_offset, 1),
            }[mode]
            next_state = forward(state, shift, origin)
            before_zero = add(origin, rotate(sub(start, origin), k - 1))
            after_zero = add(origin, rotate(sub(start, origin), k))
            restore = reverse(next_state, shift, origin)
            assert dist(restore, state) < EPS
            record.append(dict(source="coil station 0 and Seat/Sacral native landmarks",
                               build=source["build"], parent=f"{mode}/{k - 1}", identity=f"{mode}/{k}",
                               WEDGING=k, degrees=k * 90, axes={"A": [[1, 0, 0], UP, [0, 0, 1]],
                               "B": [direction_b(e) for e in ((1, 0, 0), UP, (0, 0, 1))]},
                               units="EX-TENT", origin=origin, before=state,
                               inherited_offset=sub(state, before_zero), applied_in_common_after_rotation=shift,
                               cumulative_offset=sub(next_state, after_zero), after=next_state,
                               signed_B={"origin": to_b(origin), "before": to_b(state), "after": to_b(next_state)},
                               radius=dist(at_y(next_state, origin[1]), origin), height=next_state[1],
                               pointing=rotate((0, 0, 1), k),
                               trigger="explicit preview station selection", mode="PRETEND",
                               authority="addendum · reversible comparison", TURN_before=0, TURN_after=0,
                               real_trigger=None, seated=True, human_RE_STEP_election=None,
                               authored_debit=0, chosen_occurrence="address 1, distinct retained 31",
                               restore=restore, restore_error=dist(restore, state),
                               wrong_origin_inverse=sub(reverse(next_state, shift, wrong_origin), state)))
            state = next_state
        for row in reversed(record):
            state = reverse(state, row["applied_in_common_after_rotation"], origin)
        assert dist(state, start) < EPS
        models[mode] = dict(baseline=start, steps=record, restored=state, residual=dist(state, start))
    wrong = models["fixed translation"]["steps"][0]["wrong_origin_inverse"]
    assert dist(wrong, (0, 0, 0)) > 1
    assert dist(models["fixed translation"]["steps"][0]["after"],
                models["translate then rotate"]["steps"][0]["after"]) > .2
    assert dist(models["zero"]["steps"][3]["after"], start) < EPS
    first = models["fixed translation"]["steps"][0]
    duplicate_application = forward(first["after"], first["applied_in_common_after_rotation"], origin)
    assert dist(duplicate_application, first["after"]) > 1
    return dict(parent=start, baseline_source=source["coil"]["source"], recovered_offset=initial_offset,
                control_native_pitch=native_quarter_pitch, models=models, offset_application_source=None,
                duplicate_application_counterexample=dict(before=first["before"], once=first["after"],
                                                         invalid_twice=duplicate_application,
                                                         duplicate_selection_has_no_application=True),
                first_order_counterexample=sub(models["fixed translation"]["steps"][0]["after"],
                                                models["translate then rotate"]["steps"][0]["after"]))


def sections(source, entering, forward):
    model = source["sections"]
    cuts = {}
    for chart, row in model.items():
        stations = row["hands"]["directed"]["returning"]["stations"]
        faces = {}
        for side in ("front", "rear"):
            details = row["hands"]["directed"]["returning"]["finite"][f"seat_back_{side}"]
            face = row["references"][f"seat_back_{side}"]["corners"]
            center_chain = [s["center"] for s in stations]
            rails = [[s["section"][i] for s in stations] for i in range(4)]

            def segment_hits(line):
                tests = (ray_face(p, q, face) for p, q in zip(line, line[1:]))
                return [hit for hit in tests if hit is not None and 0 <= hit["parameter"] <= 1]

            center = segment_hits(center_chain)
            hits = [segment_hits(rail) for rail in rails]
            assert len(stations) == 25
            assert len(center) == 1 and not center[0]["finite"]
            assert sum(any(hit["finite"] for hit in rail) for rail in hits) == 2
            assert dist(center[0]["uv"], details["center"][0]["uv"]) < EPS
            voicing = row["references"]["voicing"]["points"]
            neck_cup = ray_face(*voicing[1:3], face)
            assert neck_cup["finite"] and 0 < neck_cup["parameter"] < 1
            sparse = entering["native_signed"][chart]["hands"]["directed"]["returning"]["stations"]
            coarse = segment_hits([station["center"] for station in sparse])
            assert len(coarse) == 1 and coarse[0]["finite"] == (side == "front")
            faces[side] = dict(center=center, rails=hits, voicing=neck_cup,
                               decimated_reinterpolation_control=coarse[0])
        cuts[chart] = faces
    assert all(dist(cuts["A"][face]["center"][0]["point"],
                    reverse_b(cuts["B"][face]["center"][0]["point"])) < EPS for face in ("front", "rear"))
    reading = forward["independent_inverse_of_forward_construction"]
    assert reading["reverse_root_margin"] > 0
    assert sum(v < 0 for v in reading["keyboard_rail_margins"]) == 2

    # The comparable signed pointing is deliberately distinguished from the
    # separate native Workshop travel chords and from outward end normals.
    direction = source["little_stick"]["direction"]
    chords = [unit(sub(b, a)) for a, b in source["lily_charts"]["A"]]
    assert abs(dot(unit(direction), times(unit(direction), -1)) + 1) < EPS
    lily = dict(appointment="both point in the same direction",
                measured_installed_pad_mount=None, comparison_pointing_A=[direction, direction],
                comparison_pointing_B=[direction_b(direction)] * 2,
                inversion_control_dot=-1, native_workshop_chords=chords,
                native_workshop_chord_angle=degrees(atan2(sqrt(dot(cross(*chords), cross(*chords))),
                                                          dot(*chords))),
                one_stick=source["little_stick"],
                macaroni_ends=source["macaroni_ends"],
                two_leaf_trial_tangents=[model["A"]["hands"]["directed"][leaf]["stations"][0]["tangent"]
                                         for leaf in ("issuing", "returning")],
                twist_mount_and_hand_elected=None)

    left, right = (source["body"]["hips"][side] for side in ("left", "right"))
    midpoint = times(add(left, right), .5)
    trial_rise = .06
    adjusted = (at_y(left, left[1] - trial_rise / 2), at_y(right, right[1] + trial_rise / 2))
    centering = sub(source["body"]["seat"], midpoint)
    centered = [add(p, centering) for p in adjusted]
    assert abs(centered[1][1] - centered[0][1] - trial_rise) < EPS
    hips = dict(appointment="YT higher than XT", sourced_XT_YT=[left, right],
                PRETEND_delta=trial_rise, centered=centered,
                in_B=[to_b(p) for p in centered], leveled_control=right[1] - left[1],
                actual_installed_delta=None)
    half = 1 / sqrt(2)
    angles = dict(WEDGING_degrees=90, PRETEND_degrees=45, cubical_degrees=degrees(atan(half)),
                  cubical_unit=unit((1, 1, 1)), PRETEND_plane_unit=unit((0, 1, 1)),
                  A_basis=((1, 0, 0), UP, (0, 0, 1)),
                  B_basis=[direction_b(p) for p in ((1, 0, 0), UP, (0, 0, 1))])
    cage = model["A"]["references"]["cage"]["corners"]
    a, b, _, d = cage
    across, up = unit(sub(b, a)), unit(sub(d, a))
    normal = cross(across, up)
    handedness = dot(cross(across, up), normal)
    reflected = dot(cross(times(across, -1), up), normal)
    reciprocal = dot(cross(direction_b(across), direction_b(up)), direction_b(normal))
    assert handedness > 0 > reflected and abs(reciprocal - handedness) < EPS
    return dict(seat_back=cuts, XXVI_slate_and_throat=reading, lily=lily, hips=hips, angles=angles,
                Letter_hand_control={"source": "registered Cage section basis only",
                                     "A": handedness, "B": reciprocal, "reflected_across": reflected,
                                     "loaded_selected_Letter_hand": None})


HTML = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Groundward Gallery · XXV</title>
<style>
:root{color-scheme:light;background:#efece4;color:#192a32;font:17px system-ui,sans-serif}
body{max-width:1100px;margin:auto;padding:2rem}h1{margin:0 0 .2rem;font-size:clamp(2rem,6vw,3.3rem)}
p{max-width:75ch}section{background:#fffdf8;border:1px solid #d7d3c8;border-radius:12px;padding:1.1rem;margin:1rem 0}
.controls{display:flex;gap:.8rem;flex-wrap:wrap;align-items:end}label{display:grid;gap:.3rem}
button,select{font:inherit;padding:.45rem;background:white;border:1px solid #778890;border-radius:5px;color:inherit}
svg{width:100%;max-height:490px;background:#faf8ef;border-radius:6px}pre{overflow:auto;white-space:pre-wrap;font-size:.78rem}
dl{display:grid;grid-template-columns:minmax(9rem,1fr) 3fr;gap:.5rem 1rem}dd{margin:0}
@media (max-width:540px){body{padding:1rem}dl{display:block}dd{margin-bottom:.7rem}}
</style>
<header><h1>Groundward Gallery</h1><p>Bill Green XXV · CR-164 · Closure TOWARD HERE</p></header>
<section>
<div class="controls">
<label>Comparison <select id="model"></select></label>
<label>View <select id="view"><option>Ground plan</option><option>From down under</option><option>Full-height longitudinal</option></select></label>
<label>Chart <select id="chart"><option>A</option><option>B</option></select></label>
<label>WEDGING <select id="station"></select></label>
<button id="prior">Predecessor</button><button id="next">Next PRETEND</button>
<button id="restore">Restore baseline</button>
</div>
<p id="standing" role="status"></p>
<svg id="drawing" viewBox="0 0 840 400" role="img" aria-label="Groundward Gallery trial and registered references"></svg>
<dl><dt>Native Post</dt><dd>Dark blue</dd><dt>Bellows-derived axis</dt><dd>Rust dashed. Its supporting planes meet outside both finite slices.</dd>
<dt>Selected extension</dt><dd>Teal. The under-Ground bend and the regional boundary are PRETEND.</dd>
<dt>Roof at the post</dt><dd>Native Post rises to Y=6. The separate enclosing EIGHT reaches Y=8.</dd></dl>
</section>
<section><h2>Little stick and both Lily Pads</h2>
<p>The fixed A plan places the comparison pointing arrows beside the two native Macaroni endpoints. The arrows share one direction. Endpoint mounts are unregistered.</p>
<svg id="lilies" viewBox="0 0 840 220" role="img" aria-label="Macaroni endpoints, neutral little stick and two same-direction pointing arrows"></svg>
<p id="lily-summary"></p></section>
<section><h2>OUT-Reading-Menting</h2><pre id="audit"></pre></section>
<script id="data" type="application/json">__DATA__</script>
<script>
const data=JSON.parse(document.getElementById('data').textContent)
const by=id=>document.getElementById(id)
const clear=id=>{by(id).replaceChildren()}
const option=(select,value,label)=>select.add(new Option(label,value))
Object.keys(data.offsets.models).forEach(value=>option(by('model'),value,value))
for(let i=0;i<=5;i++)option(by('station'),i,i===0?'Baseline':String(i*90)+'°')
const nativeColor='#274762', derived='#aa5135', trial='#207d70'
const n=(tag,props,text,root='drawing')=>{const el=document.createElementNS('http://www.w3.org/2000/svg',tag);for(const [k,v] of Object.entries(props))el.setAttribute(k,v);if(text)el.textContent=text;by(root).append(el)}
const toB=([x,y,z])=>[x+3,z+5.02,.4-y]
function drawLily(chart){
 const row=data.finite.lily, b=chart==='B', ends=row.macaroni_ends
 clear('lilies')
 const xy=([x,,z])=>[170+(x-3)*122,170-(z+2)*79]
 const stroke=(a,z,color)=>n('polyline',{points:[xy(a),xy(z)].map(p=>p.join(',')).join(' '),stroke:color,'stroke-width':3,fill:'none'},'', 'lilies')
 const arrow=(point,length,label,color)=>{
   const end=[point[0],point[1],point[2]+length], [x,y]=xy(end)
   stroke(point,end,color)
   n('path',{d:`M${x-6} ${y+9} L${x} ${y} L${x+6} ${y+9}`,stroke:color,'stroke-width':2,fill:'none'},'','lilies')
   n('text',{x:x+8,y:y+7,fill:color,'font-size':14},label,'lilies')
 }
 ends.forEach((point,i)=>{
   const [x,y]=xy(point)
   n('circle',{cx:x,cy:y,r:4,fill:'#172733'},'','lilies')
   n('text',{x:x+8,y:y+16,fill:'#172733','font-size':14},'Macaroni end '+(i+1),'lilies')
   arrow(point,.48,'Pad '+(i+1),trial)
 })
 arrow([3,0,-2.25],row.one_stick.length,'Neutral stick',nativeColor)
 const v=b?row.comparison_pointing_B[0]:row.comparison_pointing_A[0]
 by('lily-summary').textContent='Chart '+chart+' · both comparison pointing vectors ('+v.join(', ')+'). Display positions use the two A reference endpoints.'
}
function display(){
 const id=Number(by('station').value), rows=data.offsets.models[by('model').value], step=rows.steps[id-1]
 by('prior').disabled=id===0;by('next').disabled=id===5
 const end=step?.after??rows.baseline, b=by('chart').value==='B', mode=by('view').selectedIndex
 drawLily(b?'B':'A')
 const active=data.ground_first.trials[id], ground=data.ground_first.ground
 clear('drawing')
 const local=p=>b?toB(p):p
 const viewPoint=p=>{
   const [x,y,z]=local(p), [o,u,v]=local(ground)
   const up=b?v-z:y-u, east=x-o, out=b?y-u:z-v
   if(mode===0)return [east,out]
   if(mode===1)return [east+.53*out,.29*out+.8*up]
   return [out,up]
 }
 const paths=[]
 const item=(path,color,label,dash='')=>paths.push({path,color,label,dash})
 const lift=(p,height)=>[p[0],height,p[2]]
 const proj=data.projection_first.post_ground
 const extent=data.ground_first.roof[1]
 const circle=Array.from({length:65},(_,i)=>[ground[0]+active.ext*Math.cos(i*Math.PI/32),mode===1?active.bend[1]:0,ground[2]+active.ext*Math.sin(i*Math.PI/32)])
 item(circle,'#879c9a','Ring extent trial','4 5')
 if(mode!==0){
   item([[ground[0],0,-6.5],[ground[0],0,1.5]],'#989f96','Ground')
   item([[ground[0],extent,-6.5],[ground[0],extent,1.5]],'#989f96','Post roof datum')
   const stock=data.stock['cb:table'];item([[stock[0][0],stock[1][1],stock[0][2]],[stock[1][0],stock[1][1],stock[1][2]]],'#716383','Finished Table bounds')
 }
 item([ground,data.ground_first.roof],nativeColor,'Filed Post')
 item([proj,lift(proj,extent)],derived,'Derived axis','6 5')
 item([active.under_center,active.bend,active.intersection,active.table,active.post_top],trial,'Trial Post')
 data.projection_first.slices.forEach(row=>item(row.source_entry.section,'#aa5135',''))
 item([end],'#643d90','Offset result')
 const all=paths.flatMap(row=>row.path.map(viewPoint)), xs=all.map(p=>p[0]), ys=all.map(p=>p[1])
 const [minX,maxX,minY,maxY]=[Math.min(...xs),Math.max(...xs),Math.min(...ys),Math.max(...ys)]
 const scale=Math.min(640/Math.max(1,maxX-minX),295/Math.max(1,maxY-minY))
 const px=p=>{const [x,y]=viewPoint(p);return [420+(x-(minX+maxX)/2)*scale,216-(y-(minY+maxY)/2)*scale]}
 paths.forEach(({path,color,label,dash})=>{
   const points=path.map(px)
   if(points.length>1)n('polyline',{points:points.map(p=>p.join(',')).join(' '),fill:'none',stroke:color,'stroke-width':2.3,'stroke-dasharray':dash})
   const [x,y]=points.at(-1)
   if(label){n('circle',{cx:x,cy:y,r:4,fill:color});n('text',{x:x+8,y:y-8,fill:color,'font-size':14},label)}
 })
 const pos=local(end).map(x=>x.toFixed(6)).join(', ')
 by('standing').textContent=(step?'PRETEND quarter '+id:'Saved PRETEND baseline')+' · chart '+(b?'B':'A')+' · '+pos+' · TURN 0 → 0'
 const associated={WEDGING:active, hips:data.finite.hips, Lily_Pads:data.finite.lily,
   slices:data.projection_first.slices.map(s=>({slice:s.office,uv:s.post_uv})),
   FIVE:data.projection_first.prepared_five, filed_angle:data.projection_first.purchase.A,
   actual_effect:'none', native_guards:data.native_guards}
 by('audit').textContent=JSON.stringify({operation:step??{baseline:rows.baseline,restored:rows.restored,residual:rows.residual},...associated},null,2)
}
for(const id of ['model','view','chart','station'])by(id).addEventListener('change',display)
for(const [id,delta] of [['prior',-1],['next',1]])by(id).addEventListener('click',()=>{by('station').value=Number(by('station').value)+delta;display()})
by('restore').addEventListener('click',()=>{by('station').value=0;display()})
display()
</script>
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("operands", "entering", "browser", "forward", "evidence", "viewer"):
        parser.add_argument(name, type=Path)
    paths = parser.parse_args()
    source, entering, browser, forward = (json.loads(getattr(paths, name).read_text())
                                         for name in ("operands", "entering", "browser", "forward"))
    assert source["build"] == entering["build"] == browser["build"]
    ground = ground_first(source)
    project = projection_first(source)
    assert dist(ground["axis"], project["post_axis"]) < EPS
    diff = sub(project["post_ground"], ground["ground"])
    assert dist(diff, (0, 0, 0)) > 1
    projected_radial = sub(project["prepared_five"], project["intersection_at_five_height"])
    ground_comparison = [dict(quarter=row["quarter"],
                              projection_minus_ground_trial_post=sub(project["post_ground"], row["intersection"]),
                              plane_height_residual=project["prepared_five"][1] - row["table"][1],
                              ground_to_projected_bearing_about_UP=angle(row["radial"], projected_radial, UP),
                              ordered_ground_basis_determinant=dot(cross(unit(row["radial"]),
                                                                         cross(UP, unit(row["radial"]))), UP))
                         for row in ground["trials"]]
    assert all(item["exactReturnAndReload"] and item["incrementalDebit"] == 0
               for item in browser["retained"])
    material = forward["material"]
    assert material["selected"]["address"] == 1 and len(material["ordered_reservation"]) == 31
    assert all(row["position"] is None for row in material["ordered_reservation"][1:])
    assert sum(item["marks"] == 17 for item in browser["retained"]) == 1
    output = dict(build=source["build"], source="CR-164 Groundward Gallery addendum",
                  seal="0752764506b3b34d17b2bbcd24eda2c4caa5fc4d", stock=source["stock"],
                  ground_first=ground, projection_first=project, offsets=offsets(source),
                  finite=sections(source, entering, forward), native_guards=source["guards"],
                  same_standing_comparison=dict(signed_post_residual_A=diff,
                                                signed_post_residual_B=direction_b(diff),
                                                axis_angular_residual=0, by_WEDGING=ground_comparison,
                                                required="same-occurrence finite optical correspondence and measured Post-to-Ground-to-FIVE mount"),
                  retained=dict(selected=material["selected"], ordered=material["ordered_reservation"],
                                supplied=None, gathered=None, tether=None, buoyancy=None,
                                independent_17_term=material["independent_17_term"],
                                connected=browser["retained"]))
    serialized = json.dumps(output, ensure_ascii=False, indent=2)
    paths.evidence.write_text(serialized + "\n")
    paths.viewer.write_text(HTML.replace("__DATA__", json.dumps(output, ensure_ascii=True).replace("<", "\\u003c")))


if __name__ == "__main__":
    main()
