from pathlib import Path
import subprocess,json,csv,math
import numpy as np
v=np.array
norm=np.linalg.norm
f=Path(__file__)
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='be6262bed421d8a053da81f67c51111daea8c4bc'
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-10,rtol=0)
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
rows=[]
def save(label,p,**fields):
    p=v(p);check(A(B(p)),p);check(B(A(B(p))),B(p))
    rows.append(dict(name=label,A=p,B=B(p),inverse=A(B(p)),**fields))
code="""alias PublicSituationMachineTurnZero.Architecture.{CardThreshold,AtRestDeflectioning,AtRestRoomingSurvey,AtRestStagePlate,FurnishingSurface,NinthPerch,CardMotor,AtRestRoomingSequence}
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
for i <- 0..9, s <- ~w(A B), do: nil=CardMotor.nav_regard(i,s).cob_course
rows=for i <- 1..8 do
 r=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
 p=for k <- r.pockets, do: Map.take(k,[:center,:basis,:extent,:footprint,:pretend,:eye_cap])
 [r.door,r.regarding,r.bearing,r.pivot,p,r.own_aperture.table_camera["A"].aimed.render,r.own_aperture.charts["A"].four,r.opening_cap,AtRestRoomingSurvey.read(r).opening]
end
IO.puts Jason.encode!([rows,AtRestDeflectioning.read(),AtRestStagePlate.first_touch_monitor(),FurnishingSurface.fifth_projection("A"),NinthPerch.read().optics.five_control])"""
rooms,d,s,q,ninth=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
F=v(s['faces']['A']['origin']);width,height=s['dimensions']
E=v(s['eye']);G=v([3.,0,-3]);U=v([0.,1,0])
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
def at(o,p,z):return o+(p-o)*(z-o[2])/(p[2]-o[2])
def edges(c):return v([c+[-width/2,0,0],c+[width/2,0,0]])
# Raw world matrices and projection recorded separately in each local profile.
observed=[]
observed.append(['A', 'ROOMING/02', [[-0.9486832980505138, 0, 0.31622776601683805, 0, 0, 1, 0, 0, -0.31622776601683805, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.31622776601683766, 0, 0, 1, 0, 0, -0.31622776601683766, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.316227766016838, 0, 0, 1, 0, 0, -0.316227766016838, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9087017690192811, 0, -0.41744591863046066, 0, -0.33490199181215285, 0.5969688951874429, 0.7290190628913188, 0, 0.24920222884533327, 0.802264381721315, -0.5424666911063152, 0, 5.999999999999999, 6, -1.9999999999999987, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/03', [[-0.8741572761215382, 0, -0.4856429311786321, 0, 0, 1, 0, 0, 0.4856429311786321, 0, -0.8741572761215382, 0, 3, 1.63, -3, 1], [-0.8741572761215377, 0, -0.4856429311786324, 0, 0, 1, 0, 0, 0.4856429311786324, 0, -0.8741572761215377, 0, 3, 1.63, -3, 1], [-0.8741572761215382, 0, -0.4856429311786321, 0, 0, 1, 0, 0, 0.4856429311786321, 0, -0.8741572761215382, 0, 2.9999999999999996, 1.63, -3.0000000000000004, 1], [-0.4999127158927026, 0, -0.8660757914228882, 0, -0.5504495492322885, 0.7720453775375615, 0.3177282309975846, 0, 0.668649811365226, 0.6355674118635127, -0.38595530147720947, 0, 6, 6, -1.9999999999999991, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/04', [[-0.19611613513818393, 0, -0.98058067569092, 0, 0, 1, 0, 0, 0.98058067569092, 0, -0.19611613513818393, 0, 3, 1.63, -3.0000000000000004, 1], [-0.19611613513818393, 0, -0.9805806756909202, 0, 0, 1, 0, 0, 0.9805806756909202, 0, -0.19611613513818393, 0, 3, 1.63, -3, 1], [-0.19611613513818393, 0, -0.9805806756909202, 0, 0, 1, 0, 0, 0.9805806756909202, 0, -0.19611613513818393, 0, 3, 1.63, -2.9999999999999996, 1], [0.013029124807671155, 5.551115123125783e-17, -0.999915117350841, 0, -0.5521504383813025, 0.8337134582338032, -0.007194647675034804, 0, 0.8336426904268289, 0.5521973103518638, 0.010862556701163317, 0, 6, 5.999999999999998, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/05', [[0.813733471206735, 0, -0.5812381937190965, 0, 0, 1, 0, 0, 0.5812381937190965, 0, 0.813733471206735, 0, 3, 1.63, -3, 1], [0.8137334712067348, 0, -0.5812381937190967, 0, 0, 1, 0, 0, 0.5812381937190967, 0, 0.8137334712067348, 0, 3, 1.63, -3, 1], [0.8137334712067348, 0, -0.5812381937190967, 0, 0, 1, 0, 0, 0.5812381937190967, 0, 0.8137334712067348, 0, 3, 1.63, -3, 1], [0.6413881919522724, -2.7755575615628914e-17, -0.7672165191288538, 0, -0.4282464228138386, 0.8297185643374358, -0.35801132012965065, 0, 0.6365737887875575, 0.5581819631570195, 0.5321716898096233, 0, 5.999999999999999, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/06', [[0.9191450300180579, 0, 0.3939192985791677, 0, 0, 1, 0, 0, -0.3939192985791677, 0, 0.9191450300180579, 0, 3, 1.63, -2.9999999999999996, 1], [0.9191450300180577, 0, 0.393919298579168, 0, 0, 1, 0, 0, -0.393919298579168, 0, 0.9191450300180577, 0, 3, 1.63, -3, 1], [0.9191450300180577, 0, 0.39391929857916796, 0, 0, 1, 0, 0, -0.39391929857916796, 0, 0.9191450300180577, 0, 3, 1.63, -3, 1], [0.9751419587594351, -1.3877787807814457e-17, -0.2215810467228915, 0, -0.15071996225526024, 0.7330243378014057, -0.6632939116022275, 0, 0.1624243000433899, 0.6802024111915589, 0.7148027885820006, 0, 6, 6, -2.000000000000001, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/07', [[0.5368754921931593, 0, 0.8436614877321076, 0, 0, 1, 0, 0, -0.8436614877321076, 0, 0.5368754921931593, 0, 3, 1.63, -3, 1], [0.5368754921931593, 0, 0.8436614877321076, 0, 0, 1, 0, 0, -0.8436614877321076, 0, 0.5368754921931593, 0, 3, 1.63, -3, 1], [0.5368754921931592, 0, 0.8436614877321076, 0, 0, 1, 0, 0, -0.8436614877321076, 0, 0.5368754921931592, 0, 3, 1.63, -3, 1], [0.9692529147948066, 0, 0.24606663154879682, 0, 0.19973544380585692, 0.5840567342267834, -0.7867550341065649, 0, -0.14371687322457544, 0.8117128378954866, 0.5660986920548454, 0, 6, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/08', [[-0.09053574604251846, 0, 0.995893206467704, 0, 0, 1, 0, 0, -0.995893206467704, 0, -0.09053574604251846, 0, 3, 1.63, -3, 1], [-0.09053574604251913, 0, 0.9958932064677039, 0, 0, 1, 0, 0, -0.9958932064677039, 0, -0.09053574604251913, 0, 3, 1.63, -3, 1], [-0.0905357460425189, 0, 0.995893206467704, 0, 0, 1, 0, 0, -0.995893206467704, 0, -0.0905357460425189, 0, 2.9999999999999996, 1.63, -3, 1], [0.3462391364053876, 5.551115123125783e-17, 0.9381462894566346, 0, 0.8885453250314939, 0.32085374504814557, -0.32793304141738544, 0, -0.3010077503751829, 0.947128752751483, 0.1110921235979041, 0, 5.999999999999999, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/01', [[-0.6332377902572628, 0, 0.773957299203321, 0, 0, 1, 0, 0, -0.773957299203321, 0, -0.6332377902572628, 0, 3, 1.63, -3, 1], [-0.6332377902572628, 0, 0.7739572992033209, 0, 0, 1, 0, 0, -0.7739572992033209, 0, -0.6332377902572628, 0, 3, 1.63, -3, 1], [-0.6332377902572628, 0, 0.7739572992033211, 0, 0, 1, 0, 0, -0.7739572992033211, 0, -0.6332377902572628, 0, 2.9999999999999996, 1.63, -3, 1], [-0.9596924626966366, 0, 0.28105226745796724, 0, 0.2608919167008227, 0.3719111754376694, 0.8908521119606453, 0, -0.10452647914971484, 0.9282683219762328, -0.3569203518601778, 0, 6, 6, -2.000000000000001, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['A', 'ROOMING/02', [[-0.9486832980505138, 0, 0.31622776601683805, 0, 0, 1, 0, 0, -0.31622776601683805, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.31622776601683766, 0, 0, 1, 0, 0, -0.31622776601683766, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.316227766016838, 0, 0, 1, 0, 0, -0.316227766016838, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9087017690192811, 0, -0.41744591863046066, 0, -0.33490199181215285, 0.5969688951874429, 0.7290190628913188, 0, 0.24920222884533327, 0.802264381721315, -0.5424666911063152, 0, 5.999999999999999, 6, -1.9999999999999987, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/05', [[0.813733471206735, 0, -0.5812381937190965, 0, 0, 1, 0, 0, 0.5812381937190965, 0, 0.813733471206735, 0, 3, 1.63, -3, 1], [0.8137334712067348, 0, -0.5812381937190967, 0, 0, 1, 0, 0, 0.5812381937190967, 0, 0.8137334712067348, 0, 3, 1.63, -3, 1], [0.8137334712067348, 0, -0.5812381937190967, 0, 0, 1, 0, 0, 0.5812381937190967, 0, 0.8137334712067348, 0, 3, 1.63, -3, 1], [0.6413881919522724, -2.7755575615628914e-17, -0.7672165191288538, 0, -0.4282464228138386, 0.8297185643374358, -0.35801132012965065, 0, 0.6365737887875575, 0.5581819631570195, 0.5321716898096233, 0, 5.999999999999999, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/02', [[-0.9486832980505138, 0, 0.31622776601683805, 0, 0, 1, 0, 0, -0.31622776601683805, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.31622776601683766, 0, 0, 1, 0, 0, -0.31622776601683766, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.316227766016838, 0, 0, 1, 0, 0, -0.316227766016838, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9087017690192811, 0, -0.41744591863046066, 0, -0.33490199181215285, 0.5969688951874429, 0.7290190628913188, 0, 0.24920222884533327, 0.802264381721315, -0.5424666911063152, 0, 5.999999999999999, 6, -1.9999999999999987, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/03', [[-0.8741572761215382, 0, -0.4856429311786321, 0, 0, 1, 0, 0, 0.4856429311786321, 0, -0.8741572761215382, 0, 3, 1.63, -3, 1], [-0.8741572761215377, 0, -0.4856429311786324, 0, 0, 1, 0, 0, 0.4856429311786324, 0, -0.8741572761215377, 0, 3, 1.63, -3, 1], [-0.8741572761215382, 0, -0.4856429311786321, 0, 0, 1, 0, 0, 0.4856429311786321, 0, -0.8741572761215382, 0, 2.9999999999999996, 1.63, -3.0000000000000004, 1], [-0.4999127158927026, 0, -0.8660757914228882, 0, -0.5504495492322885, 0.7720453775375615, 0.3177282309975846, 0, 0.668649811365226, 0.6355674118635127, -0.38595530147720947, 0, 6, 6, -1.9999999999999991, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/04', [[-0.19611613513818393, 0, -0.98058067569092, 0, 0, 1, 0, 0, 0.98058067569092, 0, -0.19611613513818393, 0, 3, 1.63, -3.0000000000000004, 1], [-0.19611613513818393, 0, -0.9805806756909202, 0, 0, 1, 0, 0, 0.9805806756909202, 0, -0.19611613513818393, 0, 3, 1.63, -3, 1], [-0.19611613513818393, 0, -0.9805806756909202, 0, 0, 1, 0, 0, 0.9805806756909202, 0, -0.19611613513818393, 0, 3, 1.63, -2.9999999999999996, 1], [0.013029124807671155, 5.551115123125783e-17, -0.999915117350841, 0, -0.5521504383813025, 0.8337134582338032, -0.007194647675034804, 0, 0.8336426904268289, 0.5521973103518638, 0.010862556701163317, 0, 6, 5.999999999999998, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/05', [[0.813733471206735, 0, -0.5812381937190965, 0, 0, 1, 0, 0, 0.5812381937190965, 0, 0.813733471206735, 0, 3, 1.63, -3, 1], [0.8137334712067348, 0, -0.5812381937190967, 0, 0, 1, 0, 0, 0.5812381937190967, 0, 0.8137334712067348, 0, 3, 1.63, -3, 1], [0.8137334712067348, 0, -0.5812381937190967, 0, 0, 1, 0, 0, 0.5812381937190967, 0, 0.8137334712067348, 0, 3, 1.63, -3, 1], [0.6413881919522724, -2.7755575615628914e-17, -0.7672165191288538, 0, -0.4282464228138386, 0.8297185643374358, -0.35801132012965065, 0, 0.6365737887875575, 0.5581819631570195, 0.5321716898096233, 0, 5.999999999999999, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/06', [[0.9191450300180579, 0, 0.3939192985791677, 0, 0, 1, 0, 0, -0.3939192985791677, 0, 0.9191450300180579, 0, 3, 1.63, -2.9999999999999996, 1], [0.9191450300180577, 0, 0.393919298579168, 0, 0, 1, 0, 0, -0.393919298579168, 0, 0.9191450300180577, 0, 3, 1.63, -3, 1], [0.9191450300180577, 0, 0.39391929857916796, 0, 0, 1, 0, 0, -0.39391929857916796, 0, 0.9191450300180577, 0, 3, 1.63, -3, 1], [0.9751419587594351, -1.3877787807814457e-17, -0.2215810467228915, 0, -0.15071996225526024, 0.7330243378014057, -0.6632939116022275, 0, 0.1624243000433899, 0.6802024111915589, 0.7148027885820006, 0, 6, 6, -2.000000000000001, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/07', [[0.5368754921931593, 0, 0.8436614877321076, 0, 0, 1, 0, 0, -0.8436614877321076, 0, 0.5368754921931593, 0, 3, 1.63, -3, 1], [0.5368754921931593, 0, 0.8436614877321076, 0, 0, 1, 0, 0, -0.8436614877321076, 0, 0.5368754921931593, 0, 3, 1.63, -3, 1], [0.5368754921931592, 0, 0.8436614877321076, 0, 0, 1, 0, 0, -0.8436614877321076, 0, 0.5368754921931592, 0, 3, 1.63, -3, 1], [0.9692529147948066, 0, 0.24606663154879682, 0, 0.19973544380585692, 0.5840567342267834, -0.7867550341065649, 0, -0.14371687322457544, 0.8117128378954866, 0.5660986920548454, 0, 6, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/08', [[-0.09053574604251846, 0, 0.995893206467704, 0, 0, 1, 0, 0, -0.995893206467704, 0, -0.09053574604251846, 0, 3, 1.63, -3, 1], [-0.09053574604251913, 0, 0.9958932064677039, 0, 0, 1, 0, 0, -0.9958932064677039, 0, -0.09053574604251913, 0, 3, 1.63, -3, 1], [-0.0905357460425189, 0, 0.995893206467704, 0, 0, 1, 0, 0, -0.995893206467704, 0, -0.0905357460425189, 0, 2.9999999999999996, 1.63, -3, 1], [0.3462391364053876, 5.551115123125783e-17, 0.9381462894566346, 0, 0.8885453250314939, 0.32085374504814557, -0.32793304141738544, 0, -0.3010077503751829, 0.947128752751483, 0.1110921235979041, 0, 5.999999999999999, 6, -2, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/01', [[-0.6332377902572628, 0, 0.773957299203321, 0, 0, 1, 0, 0, -0.773957299203321, 0, -0.6332377902572628, 0, 3, 1.63, -3, 1], [-0.6332377902572628, 0, 0.7739572992033209, 0, 0, 1, 0, 0, -0.7739572992033209, 0, -0.6332377902572628, 0, 3, 1.63, -3, 1], [-0.6332377902572628, 0, 0.7739572992033211, 0, 0, 1, 0, 0, -0.7739572992033211, 0, -0.6332377902572628, 0, 2.9999999999999996, 1.63, -3, 1], [-0.9596924626966366, 0, 0.28105226745796724, 0, 0.2608919167008227, 0.3719111754376694, 0.8908521119606453, 0, -0.10452647914971484, 0.9282683219762328, -0.3569203518601778, 0, 6, 6, -2.000000000000001, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
observed.append(['B', 'ROOMING/02', [[-0.9486832980505138, 0, 0.31622776601683805, 0, 0, 1, 0, 0, -0.31622776601683805, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.31622776601683766, 0, 0, 1, 0, 0, -0.31622776601683766, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9486832980505138, 0, 0.316227766016838, 0, 0, 1, 0, 0, -0.316227766016838, 0, -0.9486832980505138, 0, 3, 1.63, -3, 1], [-0.9087017690192811, 0, -0.41744591863046066, 0, -0.33490199181215285, 0.5969688951874429, 0.7290190628913188, 0, 0.24920222884533327, 0.802264381721315, -0.5424666911063152, 0, 5.999999999999999, 6, -1.9999999999999987, 1]], [2.475086853416296, 0, 0, 0, 0, 2.475086853416296, 0, 0, 0, 0, -1.0003609090341585, -1, 0, 0, -0.05000902272585397, 0]])
def unit(x):return x/norm(x)
def az(f):return math.degrees(math.atan2(f[0],f[2]))
def wrap(x):return (x+180)%360-180
def frame(o,p):
    z=unit(o-p);x=unit(np.cross(U,z));y=np.cross(z,x)
    out=np.eye(4);out[:3,:3]=v([x,y,z]).T;out[:3,3]=o
    return out
def frame_at(t,p):
    h=t.copy();h[:3,3]=p
    return h
def angular(r):
    return math.degrees(math.atan2(norm(r-r.T)/2**.5,r.trace()-1))
def clip(a,b):
    lo,hi=0.,1.
    for x,y in zip(a,b):
        if abs(y-x)<1e-14:
            if x<0:return None
        elif y>x:lo=max(lo,-x/(y-x))
        else:hi=min(hi,-x/(y-x))
    return (lo,hi) if lo<=hi else None
def limits(p):return [width/2+p[0]-F[0],width/2-p[0]+F[0],height/2+p[1]-F[1],height/2-p[1]+F[1]]
def frustum(h):
    x,y,z,w=h
    return [w+x,w-x,w+y,w-y,w+z,w-z]
def span(segment,interval):
    return 0 if not interval else (interval[1]-interval[0])*abs(segment[1,0]-segment[0,0])/width
ends=v([p['edge'] for p in d['views']['here']['charts']['A']['ordered']])[::2]
check(norm(ends[1]-ends[0]),.48)
def sight(label,o,mat=None):
    p=v([at(o,x,F[2]) for x in ends])
    required=v([at(o,x,ends[0,2]) for x in edges(F)])
    check([at(o,x,F[2]) for x in required],edges(F))
    check([at(o,x,ends[0,2]) for x in p],ends)
    raw=span(p,clip(*[limits(x) for x in p]))
    data=dict(required=required,residual=p-edges(F),physicalSpan=raw)
    if mat is not None:
        h=lambda x:mat@np.r_[x,1]
        data.update(edgeDepth=[h(x)[3] for x in edges(F)],gapDepth=[h(x)[3] for x in ends],cutDepth=[h(x)[3] for x in p],
            visibleSpan=span(p,clip(*[limits(x)+frustum(h(x)) for x in p])),edgeStock=[hits(o,x) for x in edges(F)],cutStock=[hits(o,x) for x in p])
    save(label,[o,*ends,*p],**data)
    return data
for key in ['here','table']:
    read=d['views'][key]['charts']['A'];test=sight(key,v(read['origin']))
    check(test['physicalSpan'],read['clipped_span'])
    print(key,test['physicalSpan'],test['residual'],test['required'])
views={};history={};poses={};report=[]
for chart,id,mats,projection in observed:
    idx=int(id[-1])-1
    label=chart+' '+id
    name,reg,bearing,pivot,pk,tab,face,cap,opening=rooms[idx]
    assert id==name
    P,Q=[v(x['center']) for x in pk];D=v(reg['toward'])
    check(reg['eye'],E)
    check(norm(Q-P),1.728035085019828)
    fwd=unit(P-E);check(fwd,bearing);check(unit(Q-E),fwd)
    tcam=v(tab['origin']);tgt=v(tab['target'])
    cams=[v(x).reshape(4,4).T for x in mats]
    projection=v(projection).reshape(4,4).T
    for i,(m,target) in enumerate(zip(cams,[D,P,Q,tgt])):
        o=E if i<3 else tcam
        check(m,frame(o,target))
        answer=sight(label+' '+['Door','ONE','TWO','Table'][i],o,projection@np.linalg.inv(m))
        if i==0:views[(chart,idx)]=answer
    # Local origins at Ground, Eye, both centers and back. No travel executed.
    m=cams[0]
    chain=[frame_at(m,G),m,frame_at(m,P),frame_at(m,Q),m,frame_at(m,G)]
    product=np.eye(4)
    for a,b in zip(chain,chain[1:]):product=product@np.linalg.solve(a,b)
    check(product,np.eye(4))
    for k,point in zip(pk,[P,Q]):
        check(v(k['basis']).T,m[:3,:3])
        check(norm(point-E),k['extent'])
    if chart not in history:history[chart]=[]
    if idx==1 and not history[chart]:poses[chart]=chain[0]
    if chart in poses:
        path=history[chart]
        if path:
            prev=path[-1][0];delta=np.linalg.solve(prev,chain[0]);poses[chart]=poses[chart]@delta
            yaw=wrap(az(fwd)-path[-1][1])
        else:delta=np.eye(4);yaw=0
        path.append((chain[0],az(fwd)))
        err=np.linalg.solve(chain[0],poses[chart]);check(err,np.eye(4))
        save(label+' relative', [G,E,P,Q],delta=delta,heading=az(fwd),step=yaw,positionError=norm(err[:3,3]),angularError=angular(err[:3,:3]))
        if chart=='A':report.append((idx+1,az(fwd),yaw,views[(chart,idx)]['visibleSpan']))
    save(label+' observed',[G,v(pivot),E,D,P,Q,tcam,tgt],matrices=mats,projection=projection,pockets=pk,normal=fwd,door=face,available=opening is not None,cap=cap and cap['state'],chainInverse=product)
    if idx==4 and chart=='A':
        print('05',views[(chart,idx)],'Table',answer)
        print('angle',az(fwd),'table',az(unit(tgt-tcam)),'depths',[(p-E)@fwd for p in [P,D,Q,v(face).mean(0)]])
        print('seat',hits(E,Q),'farthest',max(norm(v(p)-E) for p in pk[1]['footprint']))
for c,path in history.items():
    assert len(path)==9
    check(path[0][0],poses[c]);print(c,'return',norm(path[0][0]-poses[c]))
for i in range(8):check(views[('A',i)]['gapDepth'],views[('B',i)]['gapDepth'])
print('route',report)
room=rooms[4];P,Q=[v(k['center']) for k in room[4]];forward=unit(Q-E);right=np.cross(forward,U)
def rotate(p,sense):
    h=p-Q
    return Q+U*(h@U)+sense*np.cross(U,h)
for start,name in [(0,'Endpoint'),(-2,'Midpoint')]:
    src=v([Q+forward*i+U*j for i,j in [(start,-2),(start+4,-2),(start+4,2),(start,2)]])
    moved=v([rotate(p,-1) for p in src])
    centered=moved-(start+2)*right
    check(v([rotate(p+(start+2)*right,1) for p in centered]),src)
    print(name,'before centering',(moved-Q)@right,'centered',(centered-Q)@right,'obstructions',hits(E,Q))
    save(name+' trial',centered,source=src,moved=moved,shift=-(start+2)*right,axis=U,pivot=Q,normal=-forward,stock=[hits(E,x) for x in centered],support=None)
    if start==0:other=centered
    else:check(other,centered)
purchase=v(q['point']);tip=purchase+.01*unit(v(q['offset']))
print('offset',-2*right,'FIVE',purchase-Q,'local',v([right,U,forward])@(purchase-Q))
save('FIVE', [Q,purchase,tip],resolution=.01,receiver=None,stock=hits(Q,purchase))
save('Perch comparison',[ninth['from'],ninth['toward']],passage=ninth)
save('fixed marks',d['heights']['charts']['A'][0]['filed'],controls=d['controls'],marks=d['heights'])
for label,arr in [('native',[[3.187101451878825,1.18,-3.121679772085675],[2.842418738324553,1.18,-3.0609029099022496],[3,1.1,-3.175]]),('centered',[[3.187101451878825,1.155,-3.121679772085675],[2.842418738324553,1.205,-3.0609029099022496],[3,1.1,-3.175]])]:
    save(label,arr,backToGround=v(arr)-G)
for k in [0,1]:
    a=edges(F)[k]
    for label,c in [('Eye',E),('Table',v([6,6,-2]))]:
        p=at(c,a,ends[0,2]);check(at(c,p,F[2]),a)
        save(label+' edge inverse '+str(k),[a,p,c,G],stock=hits(c,a))
for i,r in enumerate(rooms):
    centers=[v(x['center']) for x in r[4]]
    target=unit(centers[0]-E)
    local=frame(E,centers[0])[:3,:3]
    for j,center in enumerate(centers):
        rel=local.T@(center-G)
        check(G+local@rel,center)
        save('native '+r[0]+' Pocket '+str(j+1),[G,E,center],offset=rel,gallery=az(target),native=wrap(90-az(target)),depth=(center-E)@target)
for k in ['angularError','positionError']:print(k,max(row[k] for row in rows if k in row))
print('first edge',views['A',4]['edgeStock'],'cuts',views['A',4]['cutStock'])
with f.with_suffix('.csv').open('w') as out:
    wr=csv.DictWriter(out,dict.fromkeys(k for row in rows for k in row),lineterminator='\n')
    wr.writeheader()
    for row in rows:wr.writerow({k:json.dumps(z,default=lambda x:x.tolist()) if k!='name' else z for k,z in row.items()})
ink,teal,red,blue,gray='#173448','#006f68','#b53d20','#405bac','#53697b'
def draw(step):
    chosen,h,yaw,clip0=report[step]
    i=chosen-1;info=rooms[i];current=views['A',i]
    svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 740" style="font:16px sans-serif;fill:#173448"><rect width="1120" height="740" fill="white"/>']
    def t(x,y,word,col=ink,size=16):svg.append(f'<text x="{x}" y="{y}" fill="{col}" font-size="{size}">{word}</text>')
    def line(a,b,col=gray,w=1):svg.append(f'<line x1="{a[0]}" y1="{a[1]}" x2="{b[0]}" y2="{b[1]}" stroke="{col}" stroke-width="{w}"/>')
    def dot(p,col,r):svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{col}"/>')
    def xy(p):return v([268+55*(p[0]-3),337+55*(p[2]+3)])
    t(28,37,'31    /    GALLERY BEARINGS     •     TWO TO TWO      /      be6262be',teal,21)
    t(28,73,'A  +X right, −Z up    /    B  +X′ right, −Y′ up',gray)
    for j,r in enumerate(rooms):
        col=red if j==i else teal if j==1 else gray
        a,b=[xy(k['center']) for k in r[4]]
        tip=xy(r[1]['toward'])
        line(xy(E),b,col,3 if j==i else 1)
        line(tip-[4,4],tip+[4,4],col,2);line(tip+[-4,4],tip+[4,-4],col,2)
        dot(a,col,4);dot(b,col,6)
        x,y=b+unit(b-xy(E))*27
        t(x-12,y+5,'/0'+str(j+1),col,17)
    dot(xy(E),ink,6);t(231,316,'Eye',ink)
    line(xy(ends[0]),xy(ends[1]),blue,6)
    line(xy(edges(F)[0]),xy(edges(F)[1]),teal,3)
    t(26,541,'Blue  vertex trial    /    Green line  Monitor front',blue)
    t(26,571,'Small dot  ONE    ×  Door aim    Large dot  TWO',gray)
    t(536,78,f'ROOMING /0{chosen}    •    {step+1} of 9',teal,22)
    t(536,113,f'Gallery {h:+.6f}°     /     relative step {yaw:+.6f}°')
    t(536,146,'Signed depth from the Eye Camera   /   EX-TENT',gray)
    t(536,178,'Screen L, R     '+'     '.join(f'{r:+.6f}' for r in current['edgeDepth']))
    t(536,208,'Gap L, R          '+'     '.join(f'{r:+.6f}' for r in current['gapDepth']))
    t(536,241,f'Span after finite face and Camera clipping    {clip0:.6%}',red)
    line((535,266),(1093,266))
    t(536,303,'FIVE   /   fixed section along the Eye bearing',teal,19)
    line((554,370),(1060,370),ink,2)
    for z,txt,col,y in [(0,'Eye',ink,350),(.417827,'Seat-back',red,402),(1.5,'ONE',teal,350),(3,'Aim',gray,402),(3.228035,'TWO',teal,350),(4.6,'Door face',ink,402)]:
        x=554+106*z;dot((x,370),col,5);t(x-17,y,txt,col)
    t(536,445,'TWO − ONE   1.728035085    /    excess over 1.72   +.008035085')
    t(536,482,'FOUR in SIX    /    centered trial at Pocket TWO',teal,18)
    for j in range(7):
        x=550+84*j
        line((x,502),(x,528));t(x-8,552,str(j-3))
    line((634,514),(970,514),teal,7);dot((802,514),red,5)
    t(536,582,'Endpoint pivot needs TWO left. Midpoint shift is zero.')
    line((27,607),(1092,607))
    for j,(k,ang,change,visible) in enumerate(report):
        x=54+j*121;c=red if j==step else ink
        t(x,644,f'/0{k}',c,18);t(x-18,673,f'{ang:+.3f}°',c)
    t(28,715,'Pocket selection changes aim depth. Both Camera returns close at /02. Mounted Purchase remains open.',gray)
    return ''.join(svg)+'</svg>'
frames=[draw(i) for i in range(9)]
f.with_suffix('.svg').write_text(frames[3])
f.with_suffix('.html').write_text("""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>31 • Gallery closure</title><style>body{max-width:1100px;margin:auto;color:#173448;font:16px/1.4 system-ui}button{font:inherit;color:#006f68;padding:7px 13px;border:1px solid teal;background:white;margin:4px}button:hover{background:#e7f7f6}button:disabled{opacity:.45}svg{width:100%;min-width:800px}main{overflow:auto} @page{size:A4 landscape;margin:9mm}@media print{nav{display:none}}</style>
<nav><button onclick="go(i-1)">Previous</button><button onclick="go(i+1)">Next</button><button onclick="go(3)">FIVE</button><button onclick="go(8)">Return to TWO</button><button onclick="go(0)">BACK</button> <output aria-live=polite></output></nav><main></main><script>const frames="""+json.dumps(frames)+""";let i=0;function go(j){if(j<0||j>8)return;i=j;document.querySelector('main').innerHTML=frames[i];document.querySelector('output').textContent='Step '+(i+1)+' / 9 • PRETEND';document.querySelectorAll('button')[0].disabled=i===0;document.querySelectorAll('button')[1].disabled=i===8}go(0)</script></html>""")
