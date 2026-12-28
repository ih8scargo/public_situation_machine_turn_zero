"""Station 31. Run from clean compiled 6e48f7e3f with MIX_ENV=test, NumPy and activated Mix."""
from itertools import product
import json
import subprocess
import numpy as np

cut = '6e48f7e3f6a2bddc3b39e9bb9fcca7d3c68acdc7'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip() == cut
probe = r"""
alias PublicSituationMachineTurnZero.Architecture.{AtRestScene,AtRestRestep,
  AtRestFirstTouch,CardMotor,CardRelationings,CardThreshold,Computatorium,
  EncompassingCards,ResponsiveApproach}
alias PublicSituationMachineTurnZero.Architecture.{AtRestConjoint,InauguralComingAboard,TheatreStanding}
six = AtRestConjoint.reliable_six(CardRelationings.source()["seat"])
IO.inspect({hd(six["path"]),List.last(six["path"]),six["developed"],six["engagement"]})
IO.inspect(CardMotor.source()["wall"]["path"])
for n <- 1..8 do
  id = "ROOMING/0#{n}"
  true = length(InauguralComingAboard.pockets(id)) == if(n == 1,do: 2,else: 0)
end
run = fn state,op,args ->
  {:ok,next} = CardMotor.command(state,:ft,op,Map.put(args,"holding","test"))
  next
end
initial = Map.put(CardMotor.initial(),"developed_pretend",true)
room = run.(initial,"originate_rooming",%{"name"=>"PRETEND","door"=>"ROOMING/01"})
zero = run.(room,"take_seat",%{})
nil = TheatreStanding.current_turn(zero)
[one,two] = Enum.scan(Enum.with_index(CardThreshold.source()["pockets"]),zero,fn {p,i},acc ->
  ready = run.(acc,"puff_seat",%{})
  selected = run.(ready,"elect_pocket",%{"id"=>p["key"]})
  next = run.(selected,"open_pocket",%{"id"=>p["key"],"preceding"=>i})
  true = TheatreStanding.current_turn(next)["index"] == i+1
  next
end)
first = TheatreStanding.current_turn(one)
true = hd(PublicSituationMachineTurnZero.Architecture.TraversalingPurchase.course(two)["turns"]) == first
{:ok, touch} = AtRestFirstTouch.capture(CardMotor.initial(),nil,"station31")
IO.inspect(touch["halves"],label: "unmeasured")
for row <- Computatorium.registration().inscriptions do
  IO.inspect({row.id,row.points},charlists: :as_lists)
end
for d <- ResponsiveApproach.source()["doors"] do
  r = CardThreshold.gallery_rotation(d["id"])
  true = is_nil(r.mounted) and r.pivot == r.rotated_seat
  true = r.post_pivot_residual < 1.0e-12 and r.post_inverse_residual < 1.0e-12
  true = Enum.all?(r.pockets,&(&1.inverse_residual < 1.0e-12))
  IO.inspect({r.door,r.degrees,r.signed_axis,r.post_pivot_residual,
              r.post_inverse_residual,r.outline_residual,r.threshold_residual})
end
for {y,v,expected} <- [{60,320,true},{60,92,true},{60,300,true},{60,91,false},
                       {60,0,false},{109,330,false}] do
  ^expected = AtRestRestep.upper_sweep?([300,y],[300,v])
end
things = Map.new(AtRestScene.read().things,&{&1.id,&1})
for owner <- ~w(a b), ordinal <- 0..9 do
  c = %{revision: "review", geometry_revision: 1, scope: "fixture", owner_scope: owner,
        turn: 2, draft_digest: "fixture", receiver_revision: [1,2]}
  read = fn chart ->
    req = Map.new(c,fn {k,v} -> {to_string(k),v} end) |> Map.merge(%{
      "chart"=>chart,"ordinal"=>ordinal,"elected"=>true,"mode"=>"pretending",
      "source"=>CardMotor.face(ordinal,chart)["id"]})
    for {k,v,why} <- [{"turn",1,:stale_turn},{"owner_scope","other",:foreign_owner},
      {"line",%{"bad"=>true},:wrong_line_source},{"source","other",:wrong_source},
      {"chart","C",:unregistered_chart},{"revision","old",:stale_revision},
      {"elected",false,:missing_election},{"generation",99,:stale_receiver}] do
      {:error,^why} = EncompassingCards.read(Map.put(req,k,v),c,things)
    end
    {:ok,r} = EncompassingCards.read(req,c,things)
    true = r.shared_seat.material_delta == 0 and is_nil(r.shared_seat.supported_join)
    r
  end
  [b,a,b2,a2] = Enum.map(~w(B A B A),read)
  true = b == b2 and a == a2
end
IO.puts("DATA"<>Jason.encode!(for s <- CardRelationings.source()["squares"] do
  Map.put(s,"B",Enum.map(s["boundary"],&CardRelationings.point(&1,"B")))
end))
"""
data = subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True)
log, raw = data.split('DATA')
print(log)
sq = json.loads(raw)
assert [s['id'] for s in sq] == ['grounded-HERE','constitutional:HERE','monitor-FOUR-projected-HERE','field-side']
R = np.array([[1,0,0],[0,0,1],[0,-1,0]])
offset = np.array([3,5.02,.4])
eps = 1e-12
def check(x):
    assert np.abs(x).max() < eps

check(np.array(sq[3]['sourceBoundary']) @ R.T + offset - sq[3]['boundary'])
frames = {}
for chart in ['B','boundary']:
    for name,s in zip('GCMF',sq):
        p = np.array(s[chart],dtype=float)
        check(p[-1]-p[0])
        u,v = (p[1]-p[0])/4,(p[3]-p[0])/4
        basis = np.column_stack([u,v,np.cross(u,v)])
        check(basis.T@basis-np.eye(3))
        check(np.linalg.det(basis)-1)
        if chart=='boundary' and name!='F':
            check(basis-np.array([s[k] for k in ['u','v','normal']]).T)
        center = p[:4].mean(axis=0)
        check(center-(R@s['center']+offset if chart=='B' else s['center']))
        frames[chart,name] = center,basis,p[:4]
def send(chart,i,j,p):
    a,U,_ = frames[chart,i]
    b,V,_ = frames[chart,j]
    return (p-a)@U@V.T+b

worst = 0
for i,j in product('GCMF',repeat=2):
    for chart in ['B','boundary']:
        p,q = [frames[chart,x][2] for x in (i,j)]
        t = send(chart,i,j,p)
        errors = [t-q,send(chart,j,i,t)-p]
        for k in 'GCMF':
            errors.append(send(chart,j,k,t)-send(chart,i,k,p))
        if chart=='B':
            errors.append((t-offset)@R-frames['boundary',j][2])
        worst = max(worst,np.linalg.norm(np.vstack(errors),axis=1).max())
        assert np.linalg.norm(t[0]-q[1]) > 3.99
    print(i+j,(q-p)[[0,2]].round(9).tolist())
assert worst < eps
print('max residual',worst,'component',1.1*(1-2**-.5))
