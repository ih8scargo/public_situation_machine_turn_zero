"""Compare finite signed frames from the review checkout. No live material or permissions."""
from pathlib import Path
import json
import subprocess
import numpy as np
from numpy.linalg import norm

root = Path(__file__).resolve().parent
w = json.loads((root/'native.json').read_text())
a = np.asarray
R = a([[1,0,0],[0,0,1],[0,-1,0]])
offset = a([3,5.02,.4])
errors = []


def eq(x,y):
    error = float(np.max(abs(a(x)-a(y))))
    assert error < 1e-8, (x,y)
    errors.append(error)


def unit(v):
    return v/norm(v)


def basis(face):
    p,b,c,d = a(face)
    eq(p+c,b+d)
    u,v = unit(b-p),unit(d-p)
    frame = a([u,v,np.cross(u,v)]).T
    eq(frame.T@frame,np.eye(3))
    eq(np.linalg.det(frame),1)
    return frame


def hit(poly,origin,focus,expected=None):
    p,b,_,d = a(poly)
    ray = a(focus)-origin
    system = np.column_stack((b-p,d-p,-ray))
    if abs(np.linalg.det(system)) < 1e-12:
        assert expected is None
        return None
    u,v,t = np.linalg.solve(system,a(origin)-p)
    margin = min(min(u,1-u)*norm(b-p),min(v,1-v)*norm(d-p))
    if expected:
        eq([u,v,t],[*expected['uv'],expected['parameter']])
        eq(a(origin)+t*ray,expected['point'])
        assert (margin>1e-9)==expected['inside']
    return dict(t=t,uv=[u,v],margin=margin,forward=bool(t>1e-9 and margin>1e-9))


def independent():
    ref='82de8da29c37a1d898b61544a3b6be85a30e16d7'
    path='docs/engineering/hardening-appliance-hallway/gobbs-cr135/witness.json'
    src=json.loads(subprocess.check_output(['git','show',ref+':'+path]))
    left,right=src['a'],src['b']
    assert (left['turn'],right['turn'])==(1,0) and left['term']!=right['term']
    assert right['phase']['office']=='prepared'
    # Native A and native B source arrays are each expressed in World coordinates.
    fa,fb=(a(x['screen']) for x in (left,right))
    p,q=fa.mean(0),fb.mean(0)
    m=basis(fb)@basis(fa).T
    eq(np.linalg.det(m),1)
    eq((fa-p)@m.T+q,fb)
    eq((fb-q)@m+p,fa)
    eq((fa@R.T+offset-offset)@R,fa)
    eq(basis(fa@R.T+offset),R@basis(fa))
    wrong=max(norm((fa-p)@m+q-fb,axis=1))
    mirror=basis(fb)@np.diag([-1,1,1])@basis(fa).T
    eq(np.linalg.det(mirror),-1)
    assert wrong>1
    vii=a(left['seventh'])
    other=a(right['seventh'])
    eq((vii-p)@m.T+q,other)
    # Map for a different reference pair. Compare at the named owner's HERE.
    here_miss=norm(m@(a(left['here'])-p)+q-right['here'])
    assert here_miss>1
    return dict(source=ref,records=[{k:x[k] for k in ('chart','term','turn','phase','here')} for x in (left,right)],
                screen_centers=[p.tolist(),q.tolist()],basis_map=m.tolist(),
                signed_yaw_deg=np.degrees(np.arctan2(m[0,2],m[0,0])),
                reversed_max_error=wrong,here_error=here_miss,
                reliable_error=norm(m@(a(left['road']['fromFrame']['center'])-p)+q-right['road']['fromFrame']['center']),
                authorized_transfer=None)


def inspect_views():
    states=w['states']
    first=states['first']['current']
    assert states['stage']['views']['B']['state']=='unavailable'
    assert states['pending']['current']==first
    assert states['retained']['current']['replay']==first['replay']
    assert states['fresh']['current']['replay']!=first['replay']
    assert states['retained']['current']['revision']==states['fresh']['current']['revision']
    assert states['retained']['current']['road']['registration']==first['road']['registration']
    assert states['fresh']['current']['road']['registration']!=first['road']['registration']
    wedge=first['wedging']['A']
    holes=a(wedge['openings'])@a(wedge['basis'])+wedge['here']
    corners={}
    for l,r in zip(w['corners']['A'],w['corners']['B'],strict=True):
        eq(a(l['signed'])@R.T+offset,r['signed'])
        eq(basis(l['signed']),a(l['basis']).T)
        eq(basis(r['signed']),R@basis(l['signed']))
        samples={}
        for name,uv in [('through',1),('interior',.95)]:
            v=l[name]
            x,y=a(v['eye']),a(v['focus'])
            eq(hit(l['signed'],x,y,v['hit'])['uv'],[uv,uv])
            hit(r['signed'],x@R.T+offset,y@R.T+offset,r[name]['hit'])
            samples[name]=[hit(f,x,y) for f in holes]
        corners[l['id']]=samples
    flat=a(w['corners']['A'][2]['signed'])
    gap=holes[0,:,0].min()-flat[:,0].max()
    eq(gap,.12)
    eq(holes[1]-holes[0],np.tile([0,0,.12],(4,1)))
    eq(basis(flat)[:,2],-basis(holes[0])[:,2])
    courses={}
    for key in ('first','retained','fresh'):
        state=states[key]
        t=state['current']
        assert t['machine']==first['machine'] and t['sacral']==first['sacral']
        path=a(t['road']['path'])
        eq(path[0],first['road']['path'][0])
        eq(norm(np.diff(path,axis=0),axis=1).sum(),t['road']['developed'])
        if key!='first':
            eq(t['pin'],first['tail'])
        for face in t['machine']['sixth']:
            eq(a(face['A']['corners'])@R.T+offset,face['B']['corners'])
            eq(R@a(face['A']['normal']),face['B']['normal'])
        axes=t['collar']
        eq(axes['ytToXt'],axes['xtTowardYt'][::-1])
        eq(a(axes['ytTowardYt'][1])-axes['ytTowardYt'][0],[0,6,0])
        eq(a(axes['xtTowardYt'][1])-axes['xtTowardYt'][0],[0,6,0])
        eq(t['wedging']['A']['openings'],t['wedging']['B']['openings'])
        for opening in t['wedging']['A']['openings']:
            assert opening[0][0]<opening[1][0]
        details={}
        for f,s in state['views'].items():
            view=s['receiver']
            plane=a(view['corners'])
            eq(view['second_xt'],plane[:2])
            eq(basis(plane)[:,2],view['axes']['receipt_normal'])
            eq(basis(plane)[:,0],view['axes']['xt'])
            eq(basis(plane)[:,1],view['axes']['yt'])
            assert len(view['second_xt'])==2
            hits={}
            for name,z in view['approaches'].items():
                x,y=a(z['origin']),a(z['target'])
                wall=hit(plane,x,y,z['screen'])
                vii=hit(s['seventh'],x,y,z['seventh'])
                if f=='B':
                    eq([wall['t'],vii['t']],[1,1])
                    eq(wall['uv']+vii['uv'],[.5]*4)
                    eq(x,next(j['signed'][2] for j in w['corners']['B'] if j['id']==name))
                else:
                    assert wall['margin']<0
                hits[name]=dict(screen=wall,seventh=vii)
            details[f]=hits
        # Orthogonal coordinate comparison only, not a Camera ray.
        bounds={}
        for size,entry in t['apertures'].items():
            p=entry['plane']
            xy=((path-p['center'])@basis(p['corners']))[:,:2]
            margins=p['extent']/2-np.abs(xy).max(axis=1)
            bounds[size]=dict(extent=p['extent'],projected_margins=margins.tolist(),
                              inside=int((margins>1e-9).sum()))
        courses[key]=dict(hits=details,road=bounds)
    return dict(corners=corners,openings_world=holes.tolist(),gap=gap,courses=courses)


def rotation():
    c=w['cloth']
    before,after=c['from'],c['toward']
    f=a(after['basis']).T@a(before['basis'])
    eq(np.linalg.det(f),1)
    eq((a(before['points'])-before['origin'])@f.T+after['origin'],after['points'])
    eq(a(after['points'])@R.T+offset,c['reciprocal'])
    eq(c['recovered'],before['points'])
    eq(c['relativeBearing'],-1.25)
    for side,t in w['transfer'].items():
        m=f if side=='A' else R@f@R.T
        eq(m,a(t['forward_columns']).T)
        eq(m.T,a(t['inverse_columns']).T)
        eq(m@a(t['terminal_basis']).T,a(t['head_basis']).T)
        axis=w['twist']['receiving_axis'][side.lower()]
        eq(t['head'],axis['origin'])
        u,v,n=a(t['head_basis'])
        eq(v,axis['direction'])
        half=2*np.outer(v,v)-np.eye(3)
        eq(half@u,-u)
        eq(half@n,-n)
        eq(half@half,np.eye(3))
        eq(np.linalg.det(half),1)
        marks=w['twist']['midpoint_comparisons'][side]
        for hand,tag in [(1,'positive'),(-1,'negative')]:
            mid=hand*np.cross(v,u)
            eq(mid,marks[tag+'_midpoint'])
            eq(.32*(mid@n),w['gauge']['material_presentation'][side.lower()][tag+'_mark_depth'])
    # Inherited N18/M19 ribbon stations, independent of the ideal receiving axis.
    plus,minus=(w['hands'][h]['trace'] for h in ('1','-1'))
    eq([x['degrees'] for x in plus[::4]],[0,90,180])
    eq([x['degrees'] for x in minus[::4]],[0,-90,-180])
    eq(plus[4]['normal'],-a(minus[4]['normal']))
    eq(plus[-1]['normal'],minus[-1]['normal'])
    origin=a(w['transfer']['A']['head'])
    cloth_origin=a(after['origin'])
    mismatch=norm((np.eye(3)-f)@(origin-cloth_origin))
    assert mismatch>0.01
    return dict(same_linear_different_pivot=mismatch,
                hand_separation=norm(a(plus[4]['left'])-minus[4]['left']),
                applied=w['twist']['applied'])



def face_data(poly):
    p=a(poly)
    u=unit(p[1]-p[0])
    n=unit(np.cross(u,p[-1]-p[0]))
    v=np.cross(n,u)
    edges=np.roll(p,-1,axis=0)-p
    inward=np.cross(n,edges/norm(edges,axis=1)[:,None])
    eq((p-p[0])@n,0)
    return p[0],n,inward


def margin(poly,inside,pt):
    return float(np.min(np.sum((pt-poly)*inside,axis=1)))


def coils():
    ref='82de8da29c37a1d898b61544a3b6be85a30e16d7'
    def at(path):
        return json.loads(subprocess.check_output(['git','show',ref+':'+path]))
    src=at('docs/engineering/hardening-appliance-hallway/gobbs-cr135/witness.json')
    l,r=src['a'],src['b']
    for key in ['rail','cages','triangles']:
        assert l[key]==r[key]
    rail=at(l['rail']['source'])
    assert rail['revision']==l['rail']['revision']==r['rail']['revision']
    stations=rail['samples']
    assert len(stations)==169
    path=a([s['point'] for s in stations])
    for s in stations:
        v,u=a(s['tangent']),a(s['up'])
        eq([norm(v),norm(u),v@u],[1,1,0])
    pocket=w['pocketings'][1]
    h=a(pocket['center'])
    g=a(pocket['footprint'])
    eq(basis(g),a(pocket['basis']).T)
    eq(g.mean(0),h)
    sign=np.diag([-1,1,-1])
    comparisons={}
    for k in ['first','retained','fresh']:
        t=w['states'][k]['current']
        assert t['address']==[0,0]
        theta=np.radians(t['bearing'])
        c,s=np.cos(theta),np.sin(theta)
        turn=a([[c,0,s],[0,1,0],[-s,0,c]])
        target=turn@basis(g)@sign
        wall=a(t['received']['corners'])
        eq(target,basis(wall))
        eq(wall.mean(0),h)
        eq((wall-h)@target,[[-2,-2,0],[2,-2,0],[2,2,0],[-2,2,0]])
        eq(wall[:2],w['states'][k]['views']['A']['receiver']['second_xt'])
        depths=(g-h)@target[:,2]
        eq(abs(depths),np.full(4,.15*abs(s)))
        # Nonparallel planes sharing V and H meet only on H+lambda V.
        assert norm(np.cross(target[:,2],basis(g)[:,2]))>0.1
        comparisons[k]=dict(opening_chord=t['anchor']['six'],depths=depths.tolist(),
                            common_segment=[(h+x*target[:,1]).tolist() for x in (-.1,.1)])
    cloth=w['local_cloth']
    orig=a(cloth['purchases'])
    point=a(cloth['cup'])
    unrolled=a(cloth['transported'])
    eq(orig,w['sail'])
    eq((orig-point)@a(cloth['collarBasis'])+cloth['collar'],unrolled)
    eq((unrolled-cloth['collar'])@a(cloth['collarBasis']).T,orig-point)
    wall=a(w['states']['fresh']['current']['received']['corners'])
    depths=(unrolled-h)@basis(wall)[:,2]
    eq(depths,np.full(4,depths[0]))
    assert abs(depths[0])>1
    faces={c['id']+'/'+side:c[side] for c in l['cages'] for side in ('entry','exit')}
    assert len(faces)==50
    eq(l['squares'],r['squares'])
    faces.update(l['triangles'])
    faces.update({side+'/square/'+str(i):p for side in ('a','b') for i,p in enumerate(src[side]['squares'])})
    faces.update({'sail':orig,'transported':unrolled,'pocket':g,'screen':wall,
                  'VII':w['states']['fresh']['current']['replay']['carried']})
    radius,pitch=1.5,1/(2*np.pi)
    def curve(x):
        return a([3+radius*np.cos(x),-pitch*x,-3+radius*np.sin(x)])
    def derivative(x):
        return a([-radius*np.sin(x),-pitch,radius*np.cos(x)])
    eq([curve(i*np.pi/48) for i in range(145)],src['gallery'])
    eq([curve(2*np.pi-i*np.pi/4) for i in range(17)],w['station_points'])
    assert w['gauge_station_binding'] is None
    end=curve(3*np.pi)
    eq(norm(end-path[-1]),10.295435882)
    eq(unit(derivative(3*np.pi))@stations[-1]['tangent'],0)
    def cylindrical(pt):
        delta=pt-h
        return a([delta[1],norm(delta[[0,2]])])
    bound=norm(cylindrical(end)-cylindrical(path[-1]))
    eq(bound,2.684186925)
    rows={}
    for label,face in faces.items():
        poly=a(face)
        p,n,inside=face_data(poly)
        # Bracket each monotone piece of the signed plane distance using
        # analytic derivative roots. No invented material stations.
        phase=[0.,3*np.pi]
        amp=radius*np.hypot(n[0],n[2])
        if amp>0 and abs(pitch*n[1])<=amp:
            alpha=np.arctan2(-n[0],n[2])
            beta=np.arccos(pitch*n[1]/amp)
            phase+=sorted(x for k in range(-1,4) for x in
                         (alpha+beta+2*np.pi*k,alpha-beta+2*np.pi*k) if 0<x<3*np.pi)
        phase.sort()
        depth=lambda t:(curve(t)-p)@n
        roots=[x for x in phase if abs(depth(x))<1e-10]
        for low,high in zip(phase,phase[1:]):
            if depth(low)*depth(high)>=0: continue
            for _ in range(55):
                mid=(low+high)/2
                if depth(low)*depth(mid)<=0: high=mid
                else: low=mid
            if all(abs(mid-other)>1e-8 for other in roots): roots.append(mid)
        gallery=[]
        for x in sorted(roots):
            eq(depth(x),0)
            gallery.append(dict(phase=x,margin=margin(poly,inside,curve(x)),
                                incidence=unit(derivative(x))@n))
        # Only test bounded segments of the historical sampled polyline.
        d=(path-p)@n
        cuts=[]
        coplanar=[]
        for j,(lo,hi) in enumerate(zip(d,d[1:])):
            if max(abs(lo),abs(hi))<1e-10:
                coplanar.append(j)
            elif lo*hi<=0:
                f=lo/(lo-hi)
                pt=path[j]+f*(path[j+1]-path[j])
                # Preserve the native station tangent separately from its segment chord.
                eq((pt-p)@n,0)
                eq(path[j+1]+(1-f)*(path[j]-path[j+1]),pt)
                cuts.append(dict(segment=j,fraction=f,point=pt.tolist(),
                                 tangent_at_start=stations[j]['tangent'],
                                 tangent_at_end=stations[j+1]['tangent'],
                                 chord_incidence=unit(path[j+1]-path[j])@n,
                                 margin=margin(poly,inside,pt)))
        rows[label]=dict(p=p.tolist(),edges=(poly[[1,-1]]-p).tolist(),normal=n.tolist(),
                         gallery=gallery,rail=cuts,coplanar_segments=coplanar)
    eq(rows['inscription-letter-1/entry']['gallery'][0]['margin'],-2.542797168)
    cages=[v for k,v in rows.items() if k.startswith('inscription-letter-')]
    assert len(cages)==50 and all(not x['coplanar_segments'] for x in rows.values())
    for ref,count in [('gallery',157),('rail',49)]:
        cuts=[z for c in cages for z in c[ref]]
        assert len(cuts)==count and max(z['margin'] for z in cuts)<0
    assert all(x['margin']<0 for x in rows['pocket']['rail'])
    assert all(x['margin']<0 for v in rows.values() for x in v['gallery'])
    assert [k for k,v in rows.items() if any(x['margin']>=0 for x in v['rail'])]==[
        'a/square/0','b/square/0','screen','VII']
    for face,seg in [('a/square/0',41),('screen',57),('VII',78)]:
        assert rows[face]['rail'][0]['segment']==seg
    eq(src['shared']['area'],0)
    # A registration fixes a point and aligns directed vectors. The remaining
    # infinitesimal rotations annihilate each registered vector.
    def rank(vectors):
        return 3+int(np.linalg.matrix_rank(np.vstack([np.cross(np.eye(3),u) for u in vectors])))
    u,v=a(rows['inscription-letter-1/entry']['edges'])
    assert [rank(xs) for xs in [[u],[u,-u],[u,v]]]==[5,5,6]
    assert src['visitingRail'] is None
    return dict(pocket=comparisons,cloth_depth=depths[0],rail_revision=rail['revision'],
                endpoint_lower_bound=bound,curvature=radius/(radius**2+pitch**2),
                sections=rows,visiting_rail=src['visitingRail'],assigned_phase=None)


def paired():
    results=json.loads((root/'verification.json').read_text())['pair']
    ar,br=results
    summaries={}
    for row in results:
        b=row['buttoning']
        c=row['paired']
        assert b['opened']==1 and row['opened']==row['turn']==2
        assert b['second_xt_fit'] is None and not b['current_election']
        assert c['independent_cup'] is None and c['letter_phase'] is None
        assert c['twist']['hand'] is None and not c['twist']['applied']
        assert not c['horn_acquired']
        assert c['cage']['id']=='inscription-letter-1'
        eq(basis(b['vertices']),a(b['axes']).T)
        t=a(c['cage']['from']['vertices'])
        points=(t-b['center'])@basis(b['vertices'])
        margins=np.min(a(b['extent'])/2-abs(points[:,:2]),axis=1)
        eq(margins,[x['margin'] for x in b['cap']])
        eq(points[:,2],[x['depth'] for x in b['cap']])
        assert margins.max()<0 and points[:,2].min()>0
        for key in ['origin','receiving']:
            cloth=c[key]['cloth']
            u,v=a(cloth['edges'])
            eq(norm(u),.96)
            eq(norm(v),.22)
            eq(unit(u),c[key]['tangent'])
            eq(basis(cloth['vertices']),a(c[key]['basis']).T)
        eq(basis(row['screen'])[:,0],c['receiving']['tangent'])
        eq(row['area'],.8816932424401649)
        eq(row['transit'],.667980752619751)
        summaries[row['chart']]=dict(min_cap_depth=points[:,2].min(),max_cap_depth=points[:,2].max(),
                                     best_vertex_margin=margins.max(),screen_percent=100*row['area']/16)
    for k in ('screen','seventh'):
        eq(a(ar[k])@R.T+offset,br[k])
    for k in ('origin','receiving'):
        eq(a(ar['paired'][k]['cloth']['vertices'])@R.T+offset,br['paired'][k]['cloth']['vertices'])
    return summaries


def draw(result):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    from matplotlib.patches import Rectangle
    blue,teal,red,muted='#122f49','#00796d','#b94319','#456079'
    plt.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'bill-ordered','font.family':'DejaVu Sans',
                         'axes.spines.top':False,'axes.spines.right':False,'axes.edgecolor':'#9aafbe',
                         'axes.labelcolor':muted,'xtick.color':muted,'ytick.color':muted,'font.size':10})
    fig=plt.figure(figsize=(15,8.3),facecolor='#faf9f4')
    def label(x,y,text,size=12,color=blue,strong=False):
        fig.text(x,y,text,fontsize=size,color=color,weight='bold' if strong else 'normal')
    label(.055,.934,'BILL GREEN XX    /    ORDERED TRAVERSALING FURNISHING     •     SIGNED SECTIONS',11,teal,True)
    label(.055,.854,'Where the material can be received',26,blue,True)
    label(.055,.799,'The opened locality fixes a center. Each finite surface has its own direction, width and depth.',14,muted)
    def axes(x,title):
        label(x,.703,title,15,blue,True)
        ax=fig.add_axes([x,.356,.247,.30])
        ax.grid(color='#e2e9ed')
        ax.set_axisbelow(True)
        return ax
    ax=axes(.06,'01    /02 at the Wall')
    depth=result['coiling']['pocket']['fresh']['depths'][0]
    dx=np.sqrt(.15**2-depth**2)
    ax.plot([-.23,.23],[0,0],lw=4,c=teal)
    ax.plot([dx,-dx],[depth,-depth],lw=3,c=red,marker='o')
    ax.scatter([0],[0],s=80,color=blue,zorder=5)
    ax.text(.107,.113,'a, d',color=red)
    ax.text(-.15,-.116,'b, c',color=red)
    ax.text(.05,.016,'Wall',color=teal,weight='bold')
    ax.text(.015,-.035,'H',color=blue,weight='bold')
    ax.set(xlim=(-.21,.21),ylim=(-.15,.15),xlabel='Wall U     /     detail at H',ylabel='Signed depth')
    ax.set_aspect('equal',adjustable='box')
    ax=axes(.385,'02    NINTH front')
    for x,width,c,title in [(1.12,1.7,blue,'Flat'),(2.82,.12,red,''),(2.94,1.7,teal,'Near')]:
        ax.add_patch(Rectangle((x,3.54),width,.74,color=c,alpha=.92))
        ax.text(x+width/2,3.89,title,color='white',weight='bold',ha='center')
    ax.annotate('0.12 divider',(2.88,4.28),(2.88,4.5),arrowprops=dict(arrowstyle='->',color=red),ha='center',color=red)
    ax.set(xlim=(.9,4.86),ylim=(3.35,4.65),xlabel='World X     /     Z = −1',ylabel='World Y')
    ax=axes(.708,'03    Rail crossings')
    rows=result['coiling']['sections']
    for j,(key,title) in enumerate([('a/square/0','Upper square'),('pocket','/02 footprint'),('screen','Screen'),('VII','VII'),('sail','Sail Cloth')]):
        ax.text(-5,4-j,title,ha='left',va='center',fontsize=10,color=blue)
        for cut in rows[key]['rail']:
            ok=cut['margin']>0
            ax.scatter(cut['segment']+cut['fraction'],4-j,c=teal if ok else red,marker='o' if ok else 'x',s=70,linewidths=2)
    ax.set(yticks=[],xticks=[40,60,80,100,120,140],xlim=(-10,148),ylim=(-.5,4.55),xlabel='Historical Rail segment index')
    for x,lines in zip([.06,.385,.708],[
       ['Fresh bearing +49.460593°.','The two faces share 0.20 along V.','Their common area is zero.'],
       ['The Flat faces −Z. The near face looks +Z.','The far opening lies 0.12 deeper.','A corner hit leaves both cuts to verify.'],
       ['Circles are finite. Crosses fall outside.','Screen /057 precedes VII /078 forward.','No finite Cage entry or exit is hit.']]):
        for j,line in enumerate(lines):
            label(x,.229-j*.044,line,11,blue if j==0 else muted,j==0)
    label(.055,.059,'Sources     /     /02 synthetic TURN 2    •    CR-135 Rail /000–168    •    native.json and matrix.json    •    Comparison only, no mounting or election',10,muted)
    fig.savefig(root/'sections.svg',metadata={'Date':None})
    svg=root/"sections.svg"
    svg.write_text("".join(line.rstrip()+"\n" for line in svg.read_text().splitlines()))
    import os
    if os.getenv("PREVIEW"):
        fig.savefig(Path(os.environ["PREVIEW"])/"preview.png",dpi=78)
    plt.close(fig)


if __name__=='__main__':
    result=dict(pair=independent(),receiving=inspect_views(),transport=rotation(),coiling=coils(),elected_pair=paired())
    result.update(comparisons=len(errors),max_error=max(errors))
    import sys
    if "--draw" in sys.argv:
        draw(result)
    print(json.dumps(result,indent=2,allow_nan=False))
