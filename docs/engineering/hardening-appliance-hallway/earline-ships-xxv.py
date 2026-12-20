"""Run from the pinned native root with MIX_ENV=test and compiled dependencies."""
import subprocess as sp
from tempfile import TemporaryDirectory
from pathlib import Path
from hashlib import sha256

def elixir(expr):
    return sp.check_output(["mix","run","--no-start","--no-compile","-e",
        "alias PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioning, as: M; "+expr],text=True)

old="040e259b9a2e7bdc5a96837ae33fe1a9f8c2219e"
paths=elixir("Enum.each(M.source_expectations(),fn {p,_}->IO.puts(p) end)").splitlines()
with TemporaryDirectory() as tmp:
    changed=[]
    for path in paths:
        prior=sp.check_output(["git","show",old+":"+path])
        dest=Path(tmp,path)
        dest.parent.mkdir(exist_ok=True,parents=True)
        dest.write_bytes(prior)
        if prior!=Path(path).read_bytes():
            changed.append(path)
            print(path,sha256(prior).hexdigest(),sha256(Path(path).read_bytes()).hexdigest())
    def check():
        return elixir(f'IO.puts(M.complete?(M.inspect_morphologies("{tmp}")))').strip()
    assert check()=="true"
    assert elixir('IO.puts(M.complete?(M.inspect_morphologies(".")))').strip()=="false"
    for path in changed:
        dest=Path(tmp,path)
        original=dest.read_bytes()
        dest.write_bytes(Path(path).read_bytes())
        assert check()=="false"
        dest.write_bytes(original)
    print(len(paths),"sources",len(changed),"independent substitutions rejected")

# Analytic controls in native coordinates. Illustrative owner choices from CR109.
from math import dist, sqrt, isfinite
eye=(3,1.63,-3)
target=(4.1609359488049815,1.63,-2.0501433146141057)
def calibrate(unit, six, depth, plane):
    if unit not in ('ft','m','yd') or not isfinite(six) or six<=0:
        raise ValueError('scale')
    k=six/6
    limit=dist(eye,target)*k
    if depth is None and not plane:
        raise ValueError('ambiguous')
    r=limit if depth is None else depth
    if not 0<r<=limit:
        raise ValueError('outside')
    room=[(t-e)*k*(r/limit) for e,t in zip(eye,target)]
    native=[e+d/k for e,d in zip(eye,room)]
    assert abs(dist(eye,native)*k-r)<1e-10
    assert dist([k*(v-e) for e,v in zip(eye,native)],room)<1e-10
    print(unit,room,native)
for sample in [('ft',6,None,True),('m',3,.5,False)]:
    calibrate(*sample)
for bad in [('m',0,1,True),('m',3,None,False),('ft',6,999,False)]:
    try:
        calibrate(*bad)
    except ValueError:
        continue
    raise AssertionError(bad)
# Seat to Cup in basis across, up, out. Monitor z=-1.
out=-.69*sqrt(2)
up=.81-out/sqrt(2)
assert dist((3,1+up+out/sqrt(2),-3+out/sqrt(2)),(3,1.81,-3.69))<1e-12
t=(-1+3)/(-3.69+3)
assert t<0
print("Cup",up,out,"Monitor t",t)

# Exercise Gallery reentry without editing the application or the original test.
fixture=Path('test/public_situation_machine_turn_zero/architecture/card_motor_test.exs').read_text()
marker='    assert is_nil(TheatreStanding.current_turn(away))'
assert fixture.count(marker)==1
extra='''
    assert {:ok, reopened} = Motor.command(away, :ft, "observe", %{
      "thing" => "Responsive Gallery · arrive", "reading" => %{"toward" => approached}})
    assert is_nil(TheatreStanding.current_turn(reopened))
    assert FurnishingSurface.read(reopened)["text"] == text
    assert {:ok,_} = Motor.command(reopened,:ft,"surface_open",step)
    assert {:ok, changed} = Motor.command(reopened,:ft,"ordinary_text",%{"text"=>"changed", "turn"=>"0"})
    assert {:error,_} = Motor.command(changed,:ft,"surface_open",step)
    assert is_nil(TheatreStanding.current_turn(changed))
'''
with TemporaryDirectory() as tmp:
    test=Path(tmp,'gallery_test.exs')
    test.write_text(fixture.replace(marker,marker+extra))
    sp.run(['mix','test','--no-compile','--seed','0',str(test)],check=True)
