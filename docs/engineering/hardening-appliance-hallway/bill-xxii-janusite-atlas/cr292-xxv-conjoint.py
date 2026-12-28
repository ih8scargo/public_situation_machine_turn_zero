"""Run with python3 from the compiled MIX_ENV=test Gobbs checkout at 58cf66f29."""
import json
import os
from math import dist
from pathlib import Path
from subprocess import check_output

cut = '58cf66f2999408751c1407597e2bba73c787a5e5'
assert check_output(['git','rev-parse','HEAD'], text=True).strip() == cut
# Reuse the existing disposable holding and its foreign supplier refusal.
fixture = Path('test/public_situation_machine_turn_zero/architecture/at_rest_conjoint_test.exs')
lines = fixture.read_text().splitlines()
probe = '\n'.join(['defmodule Station31 do', 'import ExUnit.Assertions',
                   *lines[3:16], 'def compare do', *lines[862:871], '''
    alias PublicSituationMachineTurnZero.Architecture.{AtRestBendingableOne,
      AtRestFiveStations, CardRelationings, TraversalingPurchase, CollarRegistration}
    medium = TraversalingPurchase.medium()
    for {face, result} <- [{"B",b},{"A",a}] do
      sign = &CardRelationings.point(&1,face)
      hip = %{points: Enum.map(~w(left right), &sign.(medium["hips"][&1])),
              sacral: sign.(medium["sacral"])}
      reg = AtRestFiveStations.read(face,hip,%{turn: 0},nil)
      for angle <- [-45,0,45] do
        fold = AtRestBendingableOne.fold(face, angle)
        assert fold.inverse_residual < 1.0e-12 and is_nil(fold.mounted_hinge)
        assert fold.material_effect == :none
      end
      section = AtRestBendingableOne.references(face).sections.pretend
      assert is_nil(section.mounted_joint) and section.before == section.exact_return
      assert is_nil(reg.material_receipt) and is_nil(reg.hip_mount)
      assert is_nil(CollarRegistration.sail_cloth(face).mounted_screen)
      assert is_nil(result.collar["valve"]["matchedAttachment"])
      IO.puts("ROW" <> Jason.encode!(%{face: face, cloth: result.collar["cupToCollar"],
        incidence: result.collar["valve"]["nativeThrough"], section: section,
        rises: Enum.map(reg.rows,& &1.signed_up), body: reg.body,
        pitch: Enum.map(reg.hip_pitches, &{&1.pitch,&1.out_reading.after,&1.returned})
               |> Enum.map(&Tuple.to_list/1)}))
    end
  end
''', *lines[898:], 'Station31.compare()'])
output = check_output(['mix','run','--no-start','--no-compile','-e',probe],
                      env=dict(os.environ,MIX_ENV='test'),text=True)
b,a = [json.loads(line[3:]) for line in output.splitlines() if line.startswith('ROW')]
assert (b['face'],a['face']) == ('B','A')
def native(p):
    x,y,z = p
    return x-3,.4-z,y-5.02

errors = []
for row in (b,a):
    assert dist(row['rises'],[0,.0375,.05,.0375,0]) < 1e-12
    cloth = row['cloth']
    for i in range(4):
        errors.append(dist(cloth['purchases'][i],cloth['recovered'][i]))
    for angle, moved, returned in row['pitch']:
        for key, p in zip(['left_xt','sacral','right_yt'],returned,strict=True):
            errors.append(dist(p,row['body'][key]))
        assert moved[1] == row['body']['sacral']
for (angle,bp,_),(theta,ap,_) in zip(b['pitch'],a['pitch'],strict=True):
    assert angle == theta
    errors.extend(dist(native(p),q) for p,q in zip(bp,ap,strict=True))
    print(angle,ap[0][1],ap[2][1],bp[0][2]-bp[2][2])
for field in ['purchases','transported','recovered']:
    for p,q in zip(b['cloth'][field],a['cloth'][field],strict=True):
        errors.append(dist(native(p),q))
for course in ['before','after']:
    for i in [0,2]:
        p,q = b['section'][course][i:i+3:2]
        u,v = a['section'][course][i:i+3:2]
        errors.extend([dist(native(p),u),dist(native(q),v),abs(q[1]-p[1]-.02)])
        print(course,p[1],q[1],v[2],u[2])
print('max',max(errors))
assert max(errors)<1e-12
print({k:a['cloth'][k] for k in ['cup','collar','signedDegrees','approach','inverseResidual']})
print(a['incidence']['collarPlane'])

stock = json.loads(Path('docs/architecture/inspectioning/machine-atlas/source-world.json').read_text())['stock']
for name in ['cb:glass','cb:monitor']:
    lo,hi = stock[name]['bounds']
    assert lo[0] <= 3 <= hi[0] and -1.7 < lo[2]
    print(name,'Y margins',1.63-lo[1],hi[1]-1.63,'forward from Eye',3+lo[2],3+hi[2])
point = (7.113443114536,3.027903482826,-1.205)
for i in range(5):
    z = -.805-.1*i
    print(24+i,'reference',native((point[0],point[1],z))[1],'P above',z-point[2])
    assert abs(native(point)[1]-1.605)<1e-12
for fraction in (.375,.5,.625):
    u = 8*(fraction-.5)
    print(fraction,'physical UP',.025*u,'cubic',.00625*u**3)
law = json.loads(Path('priv/grounding/twentieth/lawful-relationings.json').read_text())
pan = [p for line in law['piece']['fixed']['pan'] for p in line]
limits = [(min(v),max(v)) for v in zip(*pan)]
for angle,pts,_ in a['pitch']:
    for i in [0,2]:
        p = pts[i]
        assert all(limits[j][0] <= p[j] <= limits[j][1] for j in (0,2))
        assert (limits[1][0] <= p[1] <= limits[1][1]) == (angle==45 and i==2)
        print(angle,i,p,'above Pan',p[1]-limits[1][1])
