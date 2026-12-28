from pathlib import Path
import subprocess,json,csv,math
import numpy as np
v=np.array
norm=np.linalg.norm
f=Path(__file__)
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='b856ed39b3025baecf32bd5f88ec65ee7554e5ce'
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-10,rtol=0)
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
rows=[]
def save(label,p,**fields):
    p=v(p);check(A(B(p)),p);check(B(A(B(p))),B(p))
    rows.append(dict(name=label,A=p,B=B(p),inverse=A(B(p)),**fields))
code="""alias PublicSituationMachineTurnZero.Architecture.{HelicalNext,AtRestWedgingNeedle,AtRestBendingableOne,CardThreshold,AtRestRoomingSequence,CardMotor,FurnishingSurface,NinthPerch,Computatorium}
h=HelicalNext.reference()
stations=for k <- h.stations, do: (for c <- ~w(A B), do: HelicalNext.regarding_station(h,c,k.index))
rooms=for i <- 1..8 do
 g=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
 [g.door,g.regarding,Enum.map(g.pockets,& &1.center)]
end
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
for i <- 0..9, c <- ~w(A B), do: nil=CardMotor.nav_regard(i,c).cob_course
alias PublicSituationMachineTurnZero.Architecture.{InscriptionResolution,EmergingLine}
e=EmergingLine.reference()
p=Enum.map(h.roundabout.spatial,& &1.a)
l=for seq <- [p,Enum.reverse(p)], do: InscriptionResolution.transport(seq,e.developed,8)
IO.puts Jason.encode!([stations,rooms,AtRestWedgingNeedle.wedge().seam,AtRestBendingableOne.filed_square("grounded-HERE"),FurnishingSurface.fifth_projection("A"),NinthPerch.read().optics.five_control,Computatorium.ninth_join(),l,e.charts["A"].first_missing,PublicSituationMachineTurnZero.Architecture.AtRestGalleryCourse.read(CardMotor.initial()),Map.take(NinthPerch.read(),[:aperture,:origin,:supports,:optics,:readable])])"""
h,rooms,W,ground,five,perch,join,order,missing,gallery,nine=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
world=json.loads(Path('docs/architecture/inspectioning/machine-atlas/source-world.json').read_text())
stock={k[3:]:v(z['bounds']) for k,z in world['stock'].items()}
def hits(o,p):
    result=[]
    for k,(low,high) in stock.items():
        a,b=0,1
        for i,h in enumerate(p-o):
            if abs(h)<1e-12:
                if not low[i]<=o[i]<=high[i]:b=-1
            else:
                t,r=sorted([(low[i]-o[i])/h,(high[i]-o[i])/h])
                a,b=max(a,t),min(b,r)
        if a<=b+1e-12:result.append([a*norm(p-o),k,b*norm(p-o)])
    return sorted(result)
H=1.75;up=v([0.,1.,0.]);J=v([3.,H,0]);Horse=v([3.,H,-3]);U=v(order[0][12]['samples'][4]['point'])
check(ground['boundary'][:4],[[1,0,-1],[5,0,-1],[5,0,-5],[1,0,-5]])
save('Horse Post',world['fixed']['post'])
save('J to Horse and placed U13',[J,Horse,U],delta=U-J)
save('W seam',W,delta=v(W)-v([[1,H,-1],[5,H,-1]]))
save('FIVE to Perch opening',[perch['from'],perch['toward']],source=perch)
save('Perch planes',nine['aperture'][0],native=nine)
save('NINTH',[join['perch'],join['opening']],source=join)
save('Purchasing FIVE',[five['table'],five['point']])
def rectangle(x0,x1,z0,z1,y=H):return v([[x0,y,z0],[x1,y,z0],[x1,y,z1],[x0,y,z1]])
def encounter(o,d,rect):
    points=[]
    for i in range(4):
        a=rect[i];b=rect[(i+1)%4];axis=0 if a[0]==b[0] else 2
        if abs(d[axis])<1e-12:continue
        t=(a[axis]-o[axis])/d[axis];p=o+t*d
        k=(p-a)@(b-a)/((b-a)@(b-a))
        if t>=0 and -1e-10<=k<=1+1e-10:
            check(p-t*d,o)
            points.append(dict(t=t,point=p,pair=str(i+1)+'→'+str((i+1)%4+1),fraction=k))
    return sorted(points,key=lambda a:a['t'])
fixed={}
for k in ['six','eight']:
    low,hi=world[k]
    rect=rectangle(low[0],hi[0],low[2],hi[2]);fixed[k]=rect
    bottom=rect-H*up;top=bottom+hi[1]*up
    save(k+' lower',bottom,normal=up)
    save(k+' upper',top,normal=-up)
    check(top-hi[1]*up,bottom)
    save(k+' reflected floor',bottom+2*H*up,normal=-up)
def rot(p,c,a,deg):
    x=v(p)-c;t=math.radians(deg)
    return c+x*math.cos(t)+np.cross(a,x)*math.sin(t)+np.expand_dims(x@a,-1)*a*(1-math.cos(t))
data={}
for owner,z,side in [('A',-3,1),('B',3,-1)]:
    origin=v([3.,H,z]);eye=origin-.12*up
    four=rectangle(1,5,z-2,z+2);six=rectangle(0,6,z-3,z+3)
    planes=dict(FOUR=four,localSIX=six,**fixed)
    pocketdata=[]
    for i,p in enumerate(four):save(owner+str(i+1),[p-H*up,p],stock=hits(p-H*up,p))
    for label,rect in planes.items():
        save(owner+' '+label,rect)
        print(owner,label,'area',np.prod(np.maximum(0,np.minimum(four.max(0),rect.max(0))-np.maximum(four.min(0),rect.min(0)))[[0,2]]))
    for id,reg,pockets in rooms:
        chart=gallery['charts'][owner]['tuple'][id]
        d=v(chart['bearing'])
        if owner=='B':d=A(d+B([0,0,0]))
        check(d,reg['direction'])
        one,two=[v(p)-reg['eye']+origin for p in pockets]
        check(two,origin+d*3.228035085019828)
        cuts={k:encounter(origin,d,rect) for k,rect in planes.items()}
        out={k:r[0] if r else None for k,r in cuts.items()}
        local=out['FOUR']
        assert 1.5<local['t']<3.228035086
        save(owner+id,[origin,one,local['point'],two],direction=d,crossings=cuts,stock=hits(origin,two),back=two-d*3.228035085019828,actualOrigin=reg['eye'])
        pocketdata.append(dict(id=id,d=d,one=one,two=two,cuts=out,stock=hits(origin,two),seated=hits(eye,two-.12*up)))
        print(owner,id,local['pair'],round(local['t'],7),round(out['localSIX']['t'],6),*[round(out[k]['t'],5) if out[k] else '-' for k in fixed],[(r[1],round(r[0],6)) for r in hits(origin,two)])
    data[owner]=dict(center=origin,corners=four,paths=pocketdata)
    # Explicit leaves. Adjoining arms hinge at z=±1, extend one toward J.
    # Within a FOUR take either parallel flaps or a perpendicular pair.
    for name,c,axis,direction,length,span in [
        ('adjoining',v([3,H,-side]),v([1.,0,0]),v([0.,0,side]),1,2),
        ('low Z',origin-[0,0,2],v([1.,0,0]),v([0.,0,1]),2,2),
        ('high Z',origin+[0,0,2],v([1.,0,0]),v([0.,0,-1]),2,2),
        ('low X',origin-[2,0,0],v([0.,0,1]),v([1.,0,0]),2,2),
        ('high X',origin+[2,0,0],v([0.,0,1]),v([-1.,0,0]),2,2)]:
        sign=np.cross(axis,direction)@up
        src=v([c-span*axis,c+span*axis,c+span*axis+length*direction,c-span*axis+length*direction])
        for angle in [-90,-45,0,45,90]:
            q=rot(src,c,axis,sign*angle)
            check(rot(q,c,axis,-sign*angle),src);check(q[:2],src[:2])
            check(norm(q[2]-q[1]),length)
            tip=q[2:].mean(0)
            contacts=[]
            # The hinge is axis-aligned. Intersect the rotating cross-section
            # with each finite stock only over the shared axial interval.
            dim=int(np.argmax(abs(axis)))
            for key,(lo,hi) in stock.items():
                x0=max(lo[dim],c[dim]-span);x1=min(hi[dim],c[dim]+span)
                if x1<x0:continue
                shift=axis*(x0-c[dim])
                for t,k,last in hits(c+shift,tip+shift):
                    if k==key:contacts.append([float(t),k,x0,x1,float(last)])
            save(owner+' '+name+' '+str(angle),q,finiteContacts=sorted(contacts),axis=axis,pivot=c,degrees=sign*angle,developed=length,arc=length*abs(math.radians(angle)),chord=norm(q[2]-src[2]),midpoint=tip,stock=hits(c,tip))
    for delta in [-2,2]:
        moving=origin+[0,0,delta]
        for angle in [-45,45]:
            q=rot(moving,origin,v([1.,0,0]),-np.sign(delta)*angle)
            save(owner+' central hinge '+str(delta)+' '+str(angle),[origin,q],stock=hits(origin,q))
for owner in 'AB':
    for r in gallery['charts'][owner]['tuple'].values():
        check(r['separation'],1.728035085019828)
    for rotangle in [-90,-45,0,45,90]:
        z=data[owner]['center'][2]
        end=v([3.,H,z])
        opposite=[end+[0,0,j] for j in [-2,2]]
        moved=[rot(end,c,v([1.,0,0]),sign*rotangle) for c,sign in zip(opposite,[-1,1])]
        check(norm(moved[1]-moved[0]),4*(1-math.cos(math.radians(rotangle))))
        save(owner+' two joint separation '+str(rotangle),moved,gap=norm(moved[1]-moved[0]))
for theta in [-720,-630,-360,-270,0,270,360,630,720,990]:
    a=np.deg2rad(theta);p=v([3+1.5*np.cos(a),-1+theta/360,-3-1.5*np.sin(a)])
    check(360*(p[1]+1),theta)
    save('pitch control '+str(theta),p,angle=theta,source='analytic continuation' if not 0<=theta<=720 else 'within prepared range')
for fi,ri in zip(*order):
    p,q=[v(a['samples'][4]['point']) for a in (fi,ri)]
    i=fi['index'];assert fi['id']==ri['id']=='inscription-letter-'+str(i)
    check(fi['samples'][4]['address'],(i-.5)/25)
    save(fi['id'],[p,q],letter=fi['letter'],boundary=i+1,center=(i-.5)/25,gap=norm(q-p),delta=p-J,missing=missing)
    if i in [8,11,13,16,23]:print(fi['id'],p,norm(q-p))
for a,b in h:
    st=a['station'];p=v(st['point']['a']);deg=st['degrees'];t=np.deg2rad(deg)
    check(p,[3+1.5*np.cos(t),-1+deg/360,-3-1.5*np.sin(t)])
    check(B(p),b['station']['point']['regarded']);check(deg,360*(p[1]+1))
    save('station '+str(st['index']),p,degrees=deg,height=a['signed_elevation'],pitch=a['pitch'],source=a['source'])
check(U,h[2][0]['station']['point']['a'])
print('returns',*[gallery['charts'][c]['return_two'] for c in 'AB'])
def encode(x):return x.tolist() if hasattr(x,'tolist') else str(x)
with f.with_suffix('.csv').open('w') as out:
    wr=csv.DictWriter(out,dict.fromkeys(k for row in rows for k in row),lineterminator='\n')
    wr.writeheader()
    for row in rows:wr.writerow({k:json.dumps(z,default=encode) if k!='name' else z for k,z in row.items()})
template="""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>31 • The reliable ceiling</title>
<style>body{font:16px/1.45 system-ui;color:#18334a;margin:12px auto;max-width:1160px}nav{display:flex;gap:8px;flex-wrap:wrap;padding:12px;background:#eef5f5}select,button{font:inherit;color:#085f60;border:1px solid #88aaaa;background:white;padding:5px}input{vertical-align:middle}main{overflow:auto}svg{display:block;width:100%;min-width:850px}output{display:block;padding:8px;color:#075f60}@page{size:A4 landscape;margin:8mm}@media print{nav,output{display:none}body{margin:0}}</style>
<nav><label>View <select id="view"><option>FROM HERE</option><option>OVER ACROSS</option><option>UP OVER</option><option>ALONGSIDE</option></select></label><label>Room <select id="room"></select></label><label>Corner <select id="corner"><option>1</option><option>2</option><option>3</option><option>4</option></select></label>
<label>Plane <select id="plane"><option>1.750</option><option>3.500 reflection</option><option>6.000</option><option>8.000</option></select></label>
<label>Hinges <select id="pivot"><option>Adjoining</option><option>Opposite Z</option><option>Opposite X</option><option>Central crease</option></select></label>
<label>Travel <input id="travel" type=range min=-90 max=90 value=45></label>
<label>Coil <input id="coil" type=range min=0 max=16 value=14></label>
<button id="toggle">Original Eye</button><button id="hold">Withhold</button><button id="back">BACK</button></nav>
<output aria-live=polite></output><main></main><script>const data=PAYLOAD, $=s=>document.getElementById(s)
for(let i=1;i<=8;i++)$('room').add(new Option('/0'+i,i))
let raised=true
function draw(){
const across=$('view').selectedIndex===1,k=across?'B':'A',owner=data[k],idx=+$('room').value-1,r=owner.paths[idx],ang=+$('travel').value,a=ang*Math.PI/180,mode=$('pivot').selectedIndex,top=parseFloat($('plane').value),station=+$('coil').value
const ink='#18334a',blue='#4758ab',green='#00756b',red='#bc421d',gray='#6c7e89'
let s='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 738" style="font:16px sans-serif;fill:#18334a"><rect width="1140" height="738" fill="white"/>'
function text(x,y,t,c=ink,z=16){s+='<text x="'+x+'" y="'+y+'" font-size="'+z+'" fill="'+c+'">'+t+'</text>'}
function line([x,y],[u,v],c=gray,b=1,d='none'){s+='<line x1="'+x+'" y1="'+y+'" x2="'+u+'" y2="'+v+'" stroke="'+c+'" stroke-width="'+b+'" stroke-dasharray="'+d+'"/>'}
function dot([x,y],c=red,b=5){s+='<circle cx="'+x+'" cy="'+y+'" r="'+b+'" fill="'+c+'"/>'}
function path(p,c,b,d){p.slice(1).forEach((t,i)=>line(p[i],t,c,b,d))}
let flip=across?-1:1
const overhead=$("view").selectedIndex===2
const xy=([x,y,z])=>overhead?[241-32*z,325+32*(x-3)]:[172+38*(flip*(x-3)),349+38*flip*z]
function rect(x,z,w,h,c,d){path([[x,0,z],[x+w,0,z],[x+w,0,z+h],[x,0,z+h],[x,0,z]].map(xy),c,1.6,d)}
text(22,32,'31   /   THE 1.750 ELEVATIONINGS     •     '+$('view').value+'     /     '+k+'   '+r.id,green,22)
text(22,61,'Plan   •   shared XYZ    /    '+(overhead?"+X down, +Z left":across?'−X right, +Z up':'+X right, −Z up'),gray)
rect(.5,-6.5,8,8,blue);rect(1.5,-5.5,6,6,gray,'5 3')
for(const c of ['A','B']){
 const o=data[c],z=o.center[2],color=c==='A'?green:blue
 rect(0,z-3,6,6,color,'2 5');rect(1,z-2,4,4,color)
 o.corners.forEach((p,j)=>{let [x,y]=xy(p);dot([x,y],color,3);text(x+5,y-6,c+(j+1),color,14)})
 for(const row of o.paths)line(xy(o.center),xy(row.two),c===k?'#9bb2b4':'#d9e1e3',1)
 dot(xy(o.center),color)
}
line(xy(owner.center),xy(r.two),red,3)
for(const p of [r.one,r.cuts.FOUR.point,r.two])dot(xy(p),red,4)
dot(xy(owner.corners[+$('corner').value-1]),red,6)
dot(xy([3,0,0]),ink);text(overhead?252:183,overhead?330:354,'J')
text(18,640,'Solid  FOURs + fixed EIGHT',ink)
text(18,664,'Dotted  local SIX   /   dashed  fixed SIX',gray)
text(18,692,'Red  ONE → edge → TWO',red)
text(18,716,'PRETEND   /   no ceiling election',green)
const along=$('view').selectedIndex===3||mode===2
const sec=(x,y)=>[754+41*x,342-29*y]
text(477,76,(along?'Transverse X':'Longitudinal Z')+'    /    Ground datum Y = 0',ink,19)
for(const [l,h,y,col] of (along?[[-2.5,5.5,8,blue],[-1.5,4.5,6,gray]]:[[-6.5,1.5,8,blue],[-5.5,.5,6,gray]])){
 path([sec(l,0),sec(l,y),sec(h,y),sec(h,0)],col,1.5);text(sec(h,y)[0]+5,sec(h,y)[1]+4,y,col)
}
line(sec(-6.5,0),sec(6,0));line(sec(-6,top),sec(6,top),green,1.5,'5 3')
const at=along?0:-3
line(sec(at,0),sec(at,6),ink,2);dot(sec(along?0:owner.center[2],raised?1.75:1.63),red)
dot(sec(0,1.75),ink,4)
let point=station*Math.PI/4
dot(sec(along?1.5*Math.cos(point):-3-1.5*Math.sin(point),station/8-1),blue,6)
dot(sec(along?0:-4.5,-.75),green,4)
const leaves=mode===0?[[-1,1],[1,-1]]:mode===3?[[-3,-2],[-3,2],[3,-2],[3,2]]:along?[[-2,2],[2,-2]]:[[-5,2],[-1,-2],[1,2],[5,-2]]
if(!along||mode===2)for(const [x,w] of leaves){
 line(sec(x,1.75),sec(x+w,1.75),gray,2,'3 3')
 line(sec(x,1.75),sec(x+w*Math.cos(a),1.75+Math.abs(w)*Math.sin(a)),red,3)
 dot(sec(x,1.75),red,4)
}
text(479,400,'Blue  Coil '+station+'    /    '+station*45+'°    /    rise '+(station/8).toFixed(3)+'    /    Y '+(station/8-1).toFixed(3),blue)
text(479,428,'Green  placed U13    /    black  J    /    Eye reference '+(raised?'1.750':'1.630'),green)
text(479,459,$('pivot').value+'   •   '+ang+'°   •   free edge Y '+(1.75+(mode===0?1:2)*Math.sin(a)).toFixed(4),red)
text(479,502,'First positive boundary    /    EX-TENT',ink,19)
let j=0
for(const [name,value] of Object.entries(r.cuts)){
 let y=536+29*j++
 text(479,y,name);text(605,y,value?value.pair+'    t '+value.t.toFixed(6):'No forward cut',green)
 if(value)text(822,y,'('+value.point.map((q,i)=>(i===1&&!raised?1.63:q).toFixed(4)).join(', ')+')')
}
const contacts=raised?r.stock:r.seated
text(479,670,"Plan trial   •   "+(contacts.length?'stock '+contacts[0][1]+' at '+contacts[0][0].toFixed(6):'no box contact to Pocket TWO'),red)
text(479,700,'Hinges are comparisons. Fixed stock and loaded support remain separate.',gray,15)
document.querySelector('main').innerHTML=s+'</svg>'
document.querySelector('output').textContent='Selected '+k+$('corner').value+'  ('+owner.corners[+$('corner').value-1].join(', ')+') • '+(raised?'Elevated parallel course':'Seated height comparison')+' • '+$('plane').value+' reference'
$('toggle').textContent=raised?'Original Eye':'Elevated Eye'
}
function restore(){for(const s of document.querySelectorAll('select'))s.selectedIndex=0;$('room').value=5;$('travel').value=45;$('coil').value=14;raised=true;draw()}
document.querySelectorAll('select,input').forEach(a=>a.oninput=draw)
$('toggle').onclick=()=>{raised=!raised;draw()}
$('hold').onclick=()=>{$('travel').value=0;draw()}
$('back').onclick=restore;restore()</script></html>"""
f.with_suffix('.html').write_text(template.replace('PAYLOAD',json.dumps(data,default=encode)))
