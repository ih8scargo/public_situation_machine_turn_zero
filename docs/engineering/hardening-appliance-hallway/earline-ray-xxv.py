"""Cross-check the exported native geometry. Run with the JSON path as argument."""
import json
import sys
import numpy as np

with open(sys.argv[1]) as f:
    data = json.load(f)
faces = {k: np.array(v) for k, v in data['faces'].items()}
C = faces['reliable_four'].mean(0)
W = np.vstack([faces['monitor_near'], faces['monitor_far']]).mean(0)
check = lambda a, b: np.testing.assert_allclose(a, b, rtol=0, atol=1e-9)
check(C, [3, .4, -1])
check(W, [3, 2.4, -1])
R = np.array(data['reciprocal']['axes'])
O = data['reciprocal']['origin']
check(R @ R.T, np.eye(3))
check(np.linalg.det(R), 1)
for name, ray in data['fixed'].items():
    a, b, _, d = faces['crossing']
    t, u, v = np.linalg.solve(np.column_stack((ray['direction'], a-b, a-d)), a-ray['origin'])
    check([t,u,v], [ray['hit']['parameter'], *ray['hit']['uv']])
    assert (t > 0 and 0 < u < 1 and 0 < v < 1) == (name == 'eye')
    print(name, t,u,v)
for name, distances in [('six',[4.5,4.5,1.5,1.5]), ('eight',[5.5,5.5,2.5,2.5])]:
    lo, hi = np.array(data[name])
    for angle in range(-360,361):
        q = np.radians(angle)
        direction = np.array([np.sin(q),0,-np.cos(q)])
        step = min(((hi if x>0 else lo)[j]-C[j])/x for j,x in enumerate(direction) if abs(x)>1e-12)
        tip = C+step*direction
        assert np.all(lo-1e-9<=tip) and np.all(tip<=hi+1e-9)
        check((O+tip@R-O)@R.T, tip)
        if angle%90==0:
            check(step, distances[(angle//90)%4])
    print(name, distances)
for key, face in faces.items():
    a,b,c,d = face
    check(a+c,b+d)
    frame = np.column_stack((b-a,d-a))
    for i in range(17):
        for j in range(17):
            uv = np.array([i,j])/16
            target = a+frame@uv
            back = (O+target@R-O)@R.T
            check(back,target)
            check(np.linalg.lstsq(frame,back-a,rcond=None)[0], uv)
    print(key,face.mean(0))
