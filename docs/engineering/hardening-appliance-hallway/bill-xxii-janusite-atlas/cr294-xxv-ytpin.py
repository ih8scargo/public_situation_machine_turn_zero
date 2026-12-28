"""Run in the compiled Gobbs source with three synthetic capture logs as arguments."""
import subprocess,json,csv,sys,math
from pathlib import Path
source = r"""alias PublicSituationMachineTurnZero.Architecture.{CardMotor,FurnishingSurface,HeadTailRegistration,ProjectioningLaw,InscriptionResolution,CardThreshold,Computatorium,AtRestRoundaboutGallery,ClaspedSections,AtRestGalleryNav}
cards = Enum.reduce([{"ordinary_aboard",%{}},{"ordinary_text",%{"text"=>"ROOM","turn"=>"0"}},{"ordinary_square",%{"index"=>3}}],CardMotor.initial(),fn {k,v},c ->
 {:ok,n} = CardMotor.command(c,:ft,k,Map.put(v,"holding","CR-038"))
 n end)
p=FurnishingSurface.ordinary_proposal(cards)
r=HeadTailRegistration.read(p,FurnishingSurface.road_registration(p),nil)
marks=for {ch,i} <- Enum.with_index(String.graphemes("ROOM"),1), do: %{"identity"=>to_string(i),"address"=>i,"cumulativeCount"=>i,"mark"=>ch}
check=fn ms,src,h,t ->
 ledger=%{"source"=>"file","region"=>%{"holding"=>"h","pocket"=>"one"},"revision"=>FurnishingSurface.digest("ROOM"),"count"=>4,"marks"=>ms,"turn"=>t}
 c=put_in(cards,["furnishing_surface","authoredMarks"],ledger)
 AtRestGalleryNav.ordered_marks(c,src,h,"one") != nil end
[a,b,c,d]=marks
tests=[check.(marks,"file","h",0),check.(marks,"file","h",1),check.(marks,"other","h",0),check.(marks,"file","old",0),check.([a,c,b,d],"file","h",0),check.([a,b,Map.put(c,"identity","2"),d],"file","h",0)]
IO.puts Jason.encode!(%{tests: tests,strings: HeadTailRegistration.interim_strings(r,"A"),u: ProjectioningLaw.u13(InscriptionResolution.letters()),b: CardThreshold.source()["bellows"],pan: Computatorium.native_world()["stock"]["cb:seat"]["bounds"],collar: AtRestRoundaboutGallery.collar("A"),v: ClaspedSections.valve()})"""
build="f5f7aace404a809f11d93efa939deaa64acf42c3"
assert subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()==build
native=json.loads(subprocess.check_output(["mix","run","--no-start","--no-compile","-e",source],text=True).splitlines()[-1])
assert native["tests"]==[True,True,False,False,False,False]
out=Path(__file__).resolve()
rows=[["office","address","operand","signed value or ordered operands"]]
for file,n in zip(sys.argv[1:],[16,16,4],strict=True):
    lines=Path(file).read_text().splitlines()
    assert len(json.loads(lines[0][7:]))==4
    course,*doors,circuit=map(json.loads,lines[1:])
    assert course["sameTwoArrival"] and course["forwardAndReverse"]==3 and circuit["foreignRefused"]
    assert len(doors)==n and course["drift"]==circuit["drift"]==0
    for r in doors:
        assert r["build"]==build and r["fileRetained"] and r["turn"]==0
        for key in ["signedAddress","floor","outline","firstFailure"]:
            rows.append([r["owner"],r["door"]+" "+r["arrangement"],key,r[key]])
for k in ["interim_head","interim_interim_tail","road","term"]:
    rows.append(["ROOM","prospective",k,json.dumps(native["strings"][k])])
for k in ["id","center","zeroeth","native_tines","tines"]:
    rows.append(["U13","source",k,json.dumps(native["u"][k])])
V=native["v"]["references"]["Valve site"]
C=native["collar"]["origin"]
for name,(x,y,z) in zip(["Valve","Collar","Pan low","Pan high"],[V,C,*native["pan"]]):
    a,b,c=x+3,z+5.02,.4-y
    assert math.dist([a-3,.4-c,b-5.02],[x,y,z])<1e-12
    rows.extend([[name,"A","xyz",[x,y,z]],[name,"B","xyz",[a,b,c]]])
for direction in [1,-1]:
    for p in list(range(1169,1322))[::direction]:
        rows.append(["preview",p,direction,[p-1170,1320-p] if 1170<=p<=1320 else "REFUSE"])
steps=[(1230,1245),(1245,1260),(1260,1275)]
p=1275
for i,(x,y) in reversed(list(enumerate(steps,1))):
    assert p==y
    rows.append(["BACK",i,y,x])
    p=x
assert p-60==1170
stock=(1260,("lead","trail"),("ONE",),3,"ft",1)
for idx,bad in enumerate([1275,("trail","lead"),("ONE","ONE"),.9,"m",10]):
    assert stock[:idx]+(bad,)+stock[idx+1:]!=stock
corners=[(x+i,y+j) for y in range(4) for x in range(4) for i,j in [(0,0),(1,0),(1,1),(0,1)]]
assert (len(corners),len(set(corners)))==(64,25)
windows=[]
for w in native["b"]:
    h,t=w["sight"]
    l,b,z=w["opening"][0]
    r,u,_=w["opening"][2]
    def at(target,plane):
        f=(plane-h[2])/(target[2]-h[2])
        return [f,*[a+f*(v-a) for a,v in zip(h,target)]]
    I=[3,2.4,-1]
    for face,plane in zip(["NEAR","REAR","monitor"],[-1.034,-1.025,z]):
        for name,dest in [("held",I),("native",t)]:
            rows.append([face,w["angle"],name+" t xyz",at(dest,plane)])
    _,x,y,_=at(I,z)
    windows.append([l,b,r,u,x,y,*at(t,z)[1:3]])
    for drop in [0,.045]:
        margins=[x-l,r-x,y-drop-b,u-y+drop]
        rows.append(["monitor",w["angle"],str(drop)+" L R bottom top",margins])
        print(w["angle"],drop,min(margins))
print("minimum top minus maximum bottom",min(w[3] for w in windows)-max(w[1] for w in windows))
with out.with_suffix(".csv").open("w") as f:
    csv.writer(f,lineterminator="\n").writerows(rows)
print(json.dumps(windows))
