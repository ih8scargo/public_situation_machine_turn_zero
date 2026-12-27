# Station 26 · Reproducing the local comparison

[Human reading](return.md) · [Study source](study.md) · [Prepared data](witness.json) · [Entering seal](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/cec3c070456071298c6524583171f3c4080fc2d6/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-intervening-standings/interim.md)

The source checkout at e24e9e4e8ba41ed4a9897542c857d92a9d9353f9 and seal cec3c070456071298c6524583171f3c4080fc2d6 differ only in documentary records. The local Entry is 2c39c87b0d6f80a4ffb4111f792ee6fbb66edf5e. The studied candidate is 4f15b9acd271613bb99aeb03687079d794e91792. These are local commits in the accompanying bundle. The public Hallway record has its own commit.

## Coverage

- Invariants register fdd906f1a20ed1e527e398b93149864167841756. The isolated worktree needed the actual historical authority and Bill requirements Git objects. After retrieving them the unchanged preflight passed with 138 dependencies. The local Constructioning course passed. No protected files changed.
- The sealed source compiled in the test environment. The native reader ran without server startup. The prior Door fixture came from [the five-Station witness](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c987a611c644b1397a2f08797db3e27ea208c3d0/docs/correspondencing/projectioning-mobs/cr289-wobbling-square/gold-purchase/five-stations/witness.json), blob 552d332678dbf5502f9568b7a5258d432feb9119. Repeated extraction matched byte for byte. This is a detached use of native functions. It has no authenticated Door session.
- 20 side/target pairs, 40 directed cuts in A and B, 12 native Line cases and six finite controls passed. The synthetic controls cover parallel, behind origin, outside segment, boundary, outside face and interior. The native strict boundary test classifies a corner as outside. The prepared Door inverse residual was 0 in A and 4.44 × 10⁻¹⁶ in B. Native JSON retains unrounded values. The number displayed as 22.500000° is 22.500000000000004° in floating point.
- Chromium exercised the embedded HTML offline by pointer at 1260 pixels wide, touch emulation at 390 and keyboard at 850. Direct local file navigation was blocked by the managed browser, so the harness loaded the identical HTML block into an offline page. One early assertion used mixed case for the uppercase TRIAL label. Correcting that assertion gave a pass. It checked both sides, both charts, all five targets, frozen trials, angle and edge comparisons, reversal through P, loss and release, focusable controls, separate Wall readings and horizontal fit. No physical touch, speech output or calibration was measured.
- The [entering evidence](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/cec3c070456071298c6524583171f3c4080fc2d6/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-intervening-standings/interim.md) reports 914 native tests, one inherited signed SOUNDING failure involving `assets/js/app.js` and one skip. I did not rerun that suite, Mix precommit, connected appliance, protected archive signing, independent product postflight or hosted CI. This local documentation round changes no product code. The offline refusal controls are illustrative. They grant no authority.

## Reproduce

Use the exact sealed checkout with its dependencies and the linked prior witness saved as prior.json. Place the following two files beside study.md. Run `MIX_ENV=test mix run --no-start extract.exs prior.json witness.json` in the checkout with the corresponding paths, then `python verify.py` with Chromium and Python Playwright. These commands use no private data.

### extract.exs

````elixir
# Run with MIX_ENV=test mix run --no-start extract.exs <five-stations/witness.json> <output.json>
alias PublicSituationMachineTurnZero.Architecture.{CageCensus, AtRestGoldRing, AtRestBilateralPurchasing, AtRestCenterThrough, CardMotor, CardRelationings, AtRestPipeFaces, NinthPerch, Computatorium}
[prior, output] = System.argv()
d = Jason.decode!(File.read!(prior))
p = d["cross"]
a = %{native_point: p["a"], native_four: d["four"], native_center: d["origin"], native_line: p["line"], native_ordinates: p["uv"] ++ [0], pocket: d["pocket"]}
perch = NinthPerch.read()
charts = for chart <- ["A","B"], into: %{} do
  pt = &CardRelationings.point(&1, chart)
  center = pt.(d["origin"])
  targets = AtRestCenterThrough.five_targets(%{center: center, corners: Enum.map(d["four"],pt)})
  data = AtRestBilateralPurchasing.centered(center,targets,%{source: "PRETEND prior Door control"},chart)
  sides = for s <- data.sides do
    arms = for arm <- s.arms, do: Map.take(arm,[:target,:forward,:reciprocal,:return])
    s |> Map.take([:id,:from,:point_source,:face,:original_through_alongs]) |> Map.put(:arms,arms)
  end
  motor = CardMotor.originating_bar(CardMotor.initial(),chart,nil)
  controls = for [u,v] <- [d["trial"]["uv"],[0.075,-0.075*7/23],[0.075,-0.04],p["uv"],[0.075,-0.045],[0,0]] do
    r = AtRestGoldRing.locality(a,chart,%{datum: %{ordinates: [u,v,0]}})
    %{uv: [u,v],line: r.line_comparison, point: r.five.point, residual: r.five.residual, receipt: r.material_receipt}
  end
  {chart, %{sides: sides, controls: controls, motor: %{eye: motor.two.eye, cross: motor.two.resolving_cross, five: motor.five.point, bar: motor.bar.working.endpoints}, facings: Enum.map([2,5],fn j -> Map.take(CardMotor.face(j,chart),~w(id object title face returnTo course office source)) end)}}
end
cage = for {index, side} <- [{[3,3,3], 3}, {[3,4,3], 2}, {[0,0,0],0}], do: Enum.at(CageCensus.resolve(index)["faces"],side)
face = [[0,0,0],[1,0,0],[1,1,0],[0,1,0]]
limits = for {x,y} <- [{[0,0,1],[1,1,1]},{[0.5,0.5,1],[0.5,0.5,2]},{[0.5,0.5,2],[0.5,0.5,1]},{[0,0,1],[0,0,-1]},{[2,2,1],[2,2,-1]},{[0.5,0.5,1],[0.5,0.5,-1]}], do: AtRestBilateralPurchasing.bounded_cut(face,x,y)
data = %{cage: cage, limits: limits, source: "e24e9e4e8ba41ed4a9897542c857d92a9d9353f9", station: Enum.at(AtRestPipeFaces.points(),6), charts: charts, fixture: Map.take(d,~w(origin four basis cross trial pocket)), perch: %{seat: perch.groundward.seat, table: Computatorium.registration().optics.structural_table, optics: perch.optics}}
File.write!(output,Jason.encode!(data) <> "\n")

````

### verify.py

````python
"""Offline check of the CR-290 documentary study. Python 3, Playwright and Chromium."""
from pathlib import Path
from math import atan2, degrees, dist, isclose
import json, shutil, os
from playwright.sync_api import sync_playwright
root = Path(__file__).resolve().parent
html = (root/'study.md').read_text().split('````html\n')[1].split('\n````')[0]
d = json.loads((root/'witness.json').read_text())
assert json.loads(html.split('const D=')[1].split(';\nconst $=')[0]) == d
f=d['fixture']
def close(a,b):
    assert abs(a-b)<1e-9,(a,b)
def native(p,c):
    return p if c=='A' else [p[0]-3,.4-p[2],p[1]-5.02]
assert [x['status'] for x in d['limits']]==['parallel_or_coplanar','behind_origin','outside_segment','outside_face','outside_face','finite_prepared_cut']
assert d['cage'][0]['opposite']==d['cage'][1]['id'] and d['cage'][2]['opposite'] is None
assert all(s['office'] is None for s in d['cage'])
for ch,cc in d['charts'].items():
    for i,face in enumerate(cc['facings']):
        other=d['charts']['B' if ch=='A' else 'A']['facings'][i]
        assert face['returnTo']==other['id']
    for i,side in enumerate(cc['sides']):
        assert side['from']!=cc['sides'][1-i]['from']
        close(dist(native(side['from'],ch),d['charts']['A']['sides'][i]['from']),0)
        assert len(side['arms'])==5
        for a,target in zip(side['arms'],[f['origin']]+f['four']):
            close(dist(native(a['return'],ch),target),0)
            x,y=a['forward'],a['reciprocal']
            close(x['parameter']+y['parameter'],1)
            close(dist(x['point'],y['point']),0)
            assert (x['status'],y['status'])==[('outside_face','behind_origin'),('at_origin','at_target')][i]
            assert x['actual'] is None and y['actual'] is None
    for row in cc['controls']:
        assert row['receipt'] is None
        close(row['residual'],0)
        close(dist(native(row['point'],ch),f['cross']['a']),0)
        u,v=row['uv']
        if u<=0 or [u,v]==f['cross']['uv']:
            assert row['line'] is None
        else:
            close(row['line']['bisector'],(degrees(atan2(8,15))+degrees(atan2(-v,u)))/2)
            close(row['line']['preview'],v*.15/u)
close(dist(f['cross']['a'],f['trial']['a']),.037831865)
close(1.26/2,.63);close(.4/.8,.5);close(2-1.26,.74)
print('20 side/target pairs, 40 directed cuts, 12 Line cases, 6 limit controls passed.')
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=shutil.which('chromium'),args=['--no-sandbox'])
    for width,mode in [(1260,'pointer'),(390,'touch'),(850,'keyboard')]:
        pg=browser.new_page(viewport={'width':width,'height':910},has_touch=mode=='touch',offline=True)
        pg.set_default_timeout(3000)
        errors=[]
        pg.on('pageerror',lambda e: errors.append(str(e)))
        pg.set_content(html)
        loc=lambda s:pg.locator('#'+s)
        def go(s):
            el=loc(s)
            if mode=='touch': el.tap()
            elif mode=='keyboard': el.press('Enter')
            else: el.click()
        def eq(s,x):
            assert x in loc(s).inner_text(),(s,x,loc(s).inner_text())
        def fit():
            assert pg.evaluate('document.documentElement.scrollWidth<=innerWidth')
        fit()
        eq('gap','−0.030000000');eq('distance','0.037831865')
        for ch in ('B','A'):
            loc('chart').select_option(ch)
            go('freeze')
            for side in ('across','within'):
                go(side)
                assert loc('q').is_disabled()
                for i in range(5):
                    loc('target').select_option(index=i)
                    eq('cut','at origin' if side=='across' else 'outside face')
                    eq('gap','−0.030000000')
                    eq('distance','0.037831865')
                    fit()
            go('freeze')
        for cmd,gap,angle in [('contrary','−0.034347826','22.500000°'),('edge','0','28.072487°'),('past','+0.010000000','29.518122°'),('same','0','Unavailable'),('center','Unavailable','Unavailable')]:
            go(cmd);eq('gap',gap);eq('angle',angle)
            if cmd=='edge':eq('distance','0.042500000')
            if cmd=='same':
                eq('distance','0');go('datum');eq('report','Refused')
            if cmd=='contrary' and mode=='pointer' and os.getenv('SNAP'):
                pg.evaluate('window.scrollTo(0,0)')
                pg.screenshot(path=os.getenv('SNAP'),full_page=True)
        for i in range(5):go('back')
        eq('gap','−0.030000000')
        loc('q').press('ArrowLeft');eq('gap','−0.029000000')
        go('back');go('edge');loc('along').select_option('.0375')
        eq('angle','Unavailable');eq('distance','0')
        loc('q').press('ArrowLeft');eq('gap','+0.001000000');eq('distance','0.000250000')
        loc('q').press('ArrowRight');eq('angle','Unavailable')
        loc('q').press('ArrowRight');eq('gap','−0.001000000')
        go('reset');go('five');eq('cardLabel','FIVE')
        go('home');eq('plotTitle','CENTER');go('find');eq('plotTitle','/ P')
        go('restore');eq('plotTitle','CENTER');go('return');eq('plotTitle','/ TRIAL')
        eq('gap','−0.030000000')
        for el in pg.locator('details').all():
            el.locator('summary').click()
            fit()
        go('legs');eq('report','.74');go('across');eq('wtable','.63');go('second')
        eq('report','HALF');go('within');go('through');eq('report','Back through P')
        fit();go('door');eq('gap','−0.030000000')
        go('loss');assert loc('edge').is_disabled()
        go('loss');go('release');go('across');eq('gap','Released')
        assert loc('same').is_disabled()
        go('fresh');eq('gap','−0.030000000')
        assert not errors,errors
        print(mode,width,'passed')
        pg.close()
    browser.close()

````
