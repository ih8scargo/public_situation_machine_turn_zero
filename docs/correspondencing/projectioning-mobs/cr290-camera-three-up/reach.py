"""Local finite sight comparisons for 5629ddbf. No changes to the appliance."""
import csv,json,math as m,sys
from pathlib import Path
D=json.loads((Path(__file__).parent/'witness.json').read_text())
U=D['camera']
A=D['charts']['A']
O=U['optics']
def add(p,q): return [x+y for x,y in zip(p,q)]
def sub(p,q): return [x-y for x,y in zip(p,q)]
def scale(k,p): return [x*k for x in p]
def dot(p,q): return sum(x*y for x,y in zip(p,q))
def unit(v): return scale(1/m.hypot(*v),v)
def cross(p,q): return [p[i-2]*q[i-1]-p[i-1]*q[i-2] for i in range(3)]
def mean(p): return [sum(x)/len(p) for x in zip(*p)]
def B(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]
def inverse(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]
def close(p,q):
    assert (m.dist(p,q) if isinstance(p,(list,tuple)) else abs(p-q))<1.e-9,(p,q)

def interval(o,d,bounds):
    lo,hi=0.,1.
    for x,v,a,b in zip(o,d,*bounds):
        if abs(v)<1.e-12:
            if x<a or x>b: return
        else:
            p,q=sorted(((a-x)/v,(b-x)/v))
            lo,hi=max(lo,p),min(hi,q)
    if hi>lo+1.e-9 and lo<1-1.e-9: return lo,hi

def table(o,d,I):
    # Intersect the closed tabletop slab with the annulus. Keep bore and rim separate.
    x,_,z=sub(o,O['structural_table'])
    dx,_,dz=d
    a=dx*dx+dz*dz
    b=x*dx+z*dz
    cuts=list(I)
    for radius in (.32,1.5):
        disc=b*b-a*(x*x+z*z-radius*radius)
        if disc>=0 and a>1.e-18:
            cuts.extend(t for t in ((-b-m.sqrt(disc))/a,(-b+m.sqrt(disc))/a) if I[0]<t<I[1])
    cuts.sort()
    for l,h in zip(cuts,cuts[1:]):
        t=(l+h)/2
        if .32<m.hypot(x+dx*t,z+dz*t)<1.5 and h-l>1.e-9:return l

def first(o,d):
    hits=[]
    for key,bounds in U['stock'].items():
        I=interval(o,d,bounds)
        if I is None: continue
        t=table(o,d,I) if key=='cb:table' else I[0]
        if t is not None: hits.append((t,key))
    return sorted(hits)
def camera(o,target,model):
    if o is None or target is None: return dict(o=o,q=target,model=model)
    f=unit(sub(target,o))
    up=[0,1,0] if abs(f[1])<.9999999 else [0,0,-1]
    r=unit(cross(f,up))
    return dict(o=o,q=target,model=model,axes=[r,cross(r,f),f])
cams={'TABLE fixed':camera(O['invariant_camera'],O['structural_table'],'datum ray'),
      'TABLE to String':camera(O['invariant_camera'],U['sample'],'situated'),
      'Seated Eye':camera(D['eye'],U['rays']['eye']['toward'],'render'),
      'Aimed Light':camera(D['light'],U['rays']['aimed_light']['toward'],'ray'),
      'Reciprocal Eye':camera(U['rays']['reciprocal_eye']['from'],D['eye'],'render'),
      'Eye to NINTH':camera(D['eye'],U['perch'],'render'),
      'Reciprocal to NINTH':camera(U['rays']['reciprocal_eye']['from'],U['perch'],'render'),
      'Upper inherited':camera(U['rays']['upper_inherited']['from'],U['rays']['upper_inherited']['toward'],'ray'),
      'FIVE control':camera(U['rays']['five_control']['from'],U['rays']['five_control']['toward'],'ray'),
      'Snail House':camera(mean(U['seam']),None,'axis absent'),
      'Camera WITH Eye':camera(None,None,'mount absent'),
      'YT Stanchion':camera(None,None,'end frame absent'),
      'Authored aperture':camera(None,None,'receipt absent'),
      'TABLE start':camera(U['virtual']['start'],O['structural_table'],'render'),
      'TABLE up right':camera(U['virtual']['up_right'],O['structural_table'],'render'),
      'Initial orbit':camera(U['orbit']['eye'],U['orbit']['center'],'render')}
for c in A['corner']['entrances']:
    cams[c['corner']]=camera(c['from'],A['corner']['regard']['target'],'render')
T={}
def target(name,p,corners=[],n=None):
    T[name]=dict(point=p,edges=corners,normal=n)
for g in D['gallery']:
    label=g['door'][-2:]
    target('Door '+label,mean(g['four']),g['four'],g['bearing'])
    target('Hit '+label,g['hit']['point'])
    for i,p in enumerate(g['pockets']):
        target('Door '+label+' P'+str(i+1),p['center'],p['footprint'],p['basis'][2])
target('Crossing',A['corner']['regard']['target'],A['corner']['circuit'][:4],A['corner']['regard']['basis'][2])
target('String sample',U['sample'])
target('Snail SEAM',mean(U['seam']),U['seam'])
target('Moved SEAM',U['local']['seam_center'],U['local']['seam'])
target('HERE',mean(U['inner']),U['inner'])
for key,q in A['faces'].items():target(key,mean(q),q)
for r in U['rail']['stations']:target('Rail '+str(r['index']),r['point'])
for i,r in enumerate(U['rise']['points']):
    k=24+i
    target('Station '+str(k),r)
    target('Trial '+str(k),U['rise']['trial'][i])
    target('Gauge '+str(k),U['gauge'][3*i])
    if 0<i<4:
        for key in ['raised_traversal','raised_gauge']:target(key+' '+str(k),A['six']['comparisons'][i-1][key])
target('Door ONE P',A['card']['point'],A['card']['face']['four'],A['card']['face']['basis'][2])
target('U13 Bunting',A['crosswalk']['u13']['point'])
for n,t in zip(['Civic','Coil 4','Bunting 8'],A['rims']):
    target(n+' Toe',t['point'],t['ordered_rim_edge'])
target('Elected FIVE material',None)
target('NINTH',U['perch'])
target('Upper opening',U['rays']['eye']['toward'])
target('TABLE surface',O['finished_table'],U['gauge'][::3])
def view(cam,p,aspect):
    if p is None or cam.get('axes') is None:return ('unmeasured',None,None,None,None,'')
    o=cam['o']
    v=sub(p,o)
    L=m.hypot(*v)
    x,y,z=[dot(v,b) for b in cam['axes']]
    hits=first(o,v)
    stops=[(t,k) for t,k in hits if k!='cb:glass']
    t,stop=stops[0] if stops else (None,'')
    h=z*m.tan(m.radians(22))
    if L<1.e-9: status='at origin'
    elif cam['model']!='render':status='unmeasured field'
    elif z<=0:status='behind'
    elif not (.025<z<U['orbit']['far'] and abs(y)<h and abs(x)<aspect*h): status='outside'
    else: status='visible in model' if not stop else 'occluded in model'
    return status,L,z,t,stop,' '.join(k for _,k in hits)
def angles():
    a=m.degrees(m.atan(1/3))
    out=[]
    for k,r,h in [('structural',1.5,3),('finished',1.5,2.98),('aligned',1.3,2.98),('peak trial',1.3,2.93)]:
        v=m.degrees(m.atan2(r,h))
        out.append([k,v,(a+v)/2,(a+v)/2-22.5])
    for row in A['six']['comparisons']:
        for key in ['raised_traversal','raised_gauge']:
            x,y,z=sub(row[key],O['invariant_camera'])
            v=m.degrees(m.atan2(m.hypot(x,z),-y))
            out.append([key+' '+str(row['station']),v,(a+v)/2,(a+v)/2-22.5])
    return out
def plane(q,o,d):
    a,b,_,h=q
    u,v=sub(b,a),sub(h,a)
    n=unit(cross(u,v))
    if abs(dot(n,d))<1e-11:return None
    t=dot(n,sub(a,o))/dot(n,d)
    p=add(o,scale(t,d))
    uv=[dot(sub(p,a),r)/dot(r,r) for r in [u,v]]
    return [t,*uv]
def write(out):
    out.mkdir(exist_ok=True,parents=True)
    meta=dict(cameras=cams,targets=T,angles=angles())
    meta['hits']={}
    for name,c in cams.items():
        if c.get('o') is not None:
            meta['hits'][name]={}
            for tid,t in T.items():
                if t['point'] is not None:
                    hits=[first(c['o'],sub(p,c['o'])) for p in [t['point']]+t['edges']]
                    if any(hits):meta['hits'][name][tid]=hits
    meta['fixed']={g['door']: [plane(p['footprint'],D['eye'],D['gallery'][0]['bearing']) for p in g['pockets']] for g in D['gallery']}
    (out/'poses.json').write_text(json.dumps(meta,ensure_ascii=False))
    count=0
    with (out/'reach.csv').open('w',newline='') as f:
        w=csv.writer(f)
        w.writerow(['camera','model','target','sample','width','height','chart','origin','point','field_result','range','signed_forward','first_solid_t','first_solid','ordered_stock','return_error'])
        for name,cam in cams.items():
            for tid,t in T.items():
                for i,p in enumerate([t['point']]+t['edges']):
                    for width,height in [(1280,720),(390,844)]:
                        v=view(cam,p,width/height)
                        for ch in ['A','B']:
                            sign=B if ch=='B' else lambda p:p
                            err=m.dist(inverse(B(p)),p) if p else None
                            if p: close(err,0)
                            w.writerow([name,cam['model'],tid,i,width,height,ch,sign(cam['o']) if cam['o'] else None,sign(p) if p else None,*v,err])
                            count+=1
    print('Origins/offices',len(cams),'targets',len(T),'reach rows',count)
    with (out/'doors.csv').open('w',newline='') as f:
        w=csv.writer(f)
        w.writerow(['door','pocket','chart','origin','distance','signed_arrival','aperture_t','inside','first_stock','first_t','Door_02_fixed_ray_t','u','v','receiver_count','from','center','signed_normal','return_aperture_t','return_signed_arrival','return_stock','return_first_t','inverse_error'])
        for g in D['gallery']:
            for i,p in enumerate(g['pockets']):
                n=p['basis'][2]
                q=p['center']
                fixed=plane(p['footprint'],D['eye'],D['gallery'][0]['bearing']) or [None]*3
                for name in ['Seated Eye','Aimed Light','TABLE fixed','lower-left','upper-left','upper-right','lower-right']:
                    o=cams[name]['o']
                    v=sub(q,o)
                    hit=plane(U['reliable']['monitor']['corners'],o,v)
                    stocks=first(o,v)
                    rev=plane(U['reliable']['monitor']['corners'],q,scale(-1,v))
                    if hit: close(hit[0]+rev[0],1)
                    reverse=first(q,scale(-1,v))
                    for ch in ['A','B']:
                        sign=B if ch=='B' else lambda x:x
                        source,end=sign(o),sign(q)
                        normal=sub(sign(n),sign([0,0,0]))
                        inv=sub(source,end)
                        close(dot(normal,inv),-dot(n,v))
                        err=m.dist(add(end,inv),source)
                        close(err,0)
                        arrival=dot(n,v)
                        if name in ['Seated Eye','Aimed Light']:
                            orig=p['optics'][ch]['eye' if name=='Seated Eye' else 'projection']
                            close(arrival,orig['receiving']['signed'])
                            if hit: close(hit[0],orig['aperture']['parameter'])
                        w.writerow([g['door'],i+1,ch,name,m.hypot(*v),arrival,hit[0] if hit else None,hit and all(1e-9<x<1-1e-9 for x in hit[1:]),stocks[0][1] if stocks else '',stocks[0][0] if stocks else '',*fixed,D['eligible'][int(g['door'][-2:])-1],source,end,normal,rev[0] if rev else None,dot(normal,inv),reverse[0][1] if reverse else '',reverse[0][0] if reverse else '',err])
    print(angles())
if __name__=='__main__':write(Path(sys.argv[1]) if len(sys.argv)>1 else Path.cwd())

