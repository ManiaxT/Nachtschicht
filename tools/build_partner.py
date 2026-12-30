"""Blender 4.5: cooperative avatar, linear blend skin in metres, Godot Y up."""
import bpy, json, math, hashlib
from pathlib import Path
from math import sin, cos, tau
from mathutils import Vector
assert bpy.app.background
bpy.ops.wm.read_factory_settings(use_empty=True)
root=Path(__file__).resolve().parents[1]
out=root/'output'/'Koop-Rig'
out.mkdir(parents=True,exist_ok=True)
(root/'tmp').mkdir(exist_ok=True)
def xyz(v):
    x,y,z=v
    return (x,-z,y)
def game(v):
    return [round(a,6) for a in (v.x,v.z,-v.y)]
arm=bpy.data.armatures.new('Human')
rig=bpy.data.objects.new('Team',arm)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
layout=[]
def bone(name,parent,h,t):
    b=arm.edit_bones.new(name)
    b.head,b.tail=xyz(h),xyz(t)
    if parent: b.parent=arm.edit_bones[parent]
    layout.append([name,parent,h,t])
bone('Root','',(0,0,0),(0,0,-.12))
bone('Pelvis','Root',(0,.905,0),(0,1.005,0))
bone('Spine','Pelvis',(0,1.005,0),(0,1.185,0))
bone('Chest','Spine',(0,1.185,0),(0,1.435,0))
bone('Neck','Chest',(0,1.435,0),(0,1.54,-.024))
bone('Head','Neck',(0,1.54,-.024),(0,1.77,-.045))
for s,suf in [(-1,'.L'),(1,'.R')]:
    shoulder=(s*.213,1.395,0)
    elbow=(s*.213,1.081,0)
    wrist=(s*.213,.793,0)
    bone('Clavicle'+suf,'Chest',(s*.052,1.421,0),shoulder)
    bone('Upper'+suf,'Clavicle'+suf,shoulder,elbow)
    bone('Forearm'+suf,'Upper'+suf,elbow,wrist)
    bone('Hand'+suf,'Forearm'+suf,wrist,(s*.213,.688,0))
    hip=(s*.099,.905,0)
    knee=(s*.099,.474,0)
    ankle=(s*.099,.087,0)
    ball=(s*.099,.033,-.126)
    bone('Thigh'+suf,'Pelvis',hip,knee)
    bone('Shin'+suf,'Thigh'+suf,knee,ankle)
    bone('Foot'+suf,'Shin'+suf,ankle,ball)
    bone('Toe'+suf,'Foot'+suf,ball,(s*.099,.031,-.195))
bpy.ops.object.mode_set(mode='OBJECT')
rig.show_in_front=True
arm.display_type='OCTAHEDRAL'
palette=[('Canvas','696650',13),('Webbing','817656',8),('Pads','303638',1),
         ('Boot','443e32',14),('Sole','161b1f',1),('Team','48c5ba',3),('Piping','959174',8)]
mats=[]
for name,hexcode,k in palette:
    m=bpy.data.materials.new(name)
    m.diffuse_color=tuple((a/255.)**2.2 for a in bytes.fromhex(hexcode))+(1.,)
    mats.append(m)
def mix(a,b,u):
    u=min(1.,max(0.,u))
    u=u*u*(3-2*u)
    return {a:1-u,b:u}
def build(high):
    verts,faces,groups,labels=[],[],[],[]
    def loft(cx,rows,weights,mat=0,n=12,power=1.,fold=0.):
        # Rows descend. Rounded rectangular profiles for pockets, boots and welt.
        n=n if high else max(6,n-4)
        start=len(verts)
        def curve(a):return math.copysign(abs(a)**power,a)
        for j,(y,w,d,z) in enumerate(rows):
            g=weights(y) if callable(weights) else {weights:1}
            for i in range(n):
                a=tau*i/n
                k=1+fold*(.52*sin(3*a+28*y)+.48*cos(5*a-33*y))
                verts.append(xyz((cx+w*k*curve(cos(a)),y+fold*.080*sin(a*2+37*y),z+d*k*curve(sin(a)))))
                groups.append(g)
                labels.append(mat)
                if j:
                    p=start+(j-1)*n+i
                    q=start+(j-1)*n+(i+1)%n
                    faces.append((p,q,q+n,p+n))
        faces.append(tuple(reversed(range(start,start+n))))
        end=len(verts)
        faces.append(tuple(range(end-n,end)))
    def torso(y):
        if y<1.09: return mix('Pelvis','Spine',(y-.945)/.14)
        if y<1.33: return mix('Spine','Chest',(y-1.09)/.16)
        return mix('Chest','Neck',(y-1.42)/.10)
    loft(0,[(1.551,.077,.076,-.023),(1.493,.088,.083,-.012),(1.459,.161,.102,0),
            (1.42,.209,.118,0),(1.368,.202,.125,0),(1.303,.196,.134,-.005),
            (1.18,.167,.112,0),(1.086,.157,.108,0),(1.045,.171,.118,.004),
            (1.008,.164,.111,0),(.953,.174,.118,.006),(.897,.181,.124,.016),
            (.856,.166,.106,.017),(.826,.116,.085,.014)],torso,n=16,fold=.025)
    loft(0,[(1.024,.17,.12,0),(1.017,.182,.128,0),(.971,.182,.128,0),(.966,.17,.118,0)],'Pelvis',2,16,.91)
    for s,suf in [(-1,'.L'),(1,'.R')]:
        x=s*.099
        a=s*.213
        th,sh,ft=['Thigh'+suf,'Shin'+suf,'Foot'+suf]
        up,fore='Upper'+suf,'Forearm'+suf
        def sleeve(y):
            if y>1.335: return mix(up,'Clavicle'+suf,(y-1.346)/.135)
            return mix(fore,up,(y-1.015)/.135)
        loft(a,[(1.463,.032,.039,0),(1.444,.068,.07,0),(1.408,.087,.089,0),
                (1.363,.086,.091,0),(1.303,.079,.084,.003),(1.254,.075,.079,0),
                (1.208,.071,.075,0),(1.152,.064,.068,0),(1.125,.071,.073,0),
                (1.105,.065,.062,0),(1.082,.064,.068,.005),(1.058,.064,.067,0),
                (1.032,.069,.066,0),(.991,.068,.067,0),(.925,.059,.062,0),
                (.905,.064,.065,0),(.886,.055,.057,0),(.864,.06,.061,0),
                (.82,.048,.051,0),(.782,.043,.045,0)],sleeve,fold=.044)
        loft(a,[(1.298,.08,.086,0),(1.266,.08,.084,0)],up,5)
        loft(a,[(.845,.054,.056,0),(.833,.056,.055,0),(.794,.049,.05,0),(.778,.045,.045,0)],fore,2)
        def trousers(y):
            if y>.817:return mix(th,'Pelvis',(y-.825)/.135)
            return mix(sh,th,(y-.409)/.135)
        loft(x,[(.964,.074,.083,.012),(.923,.086,.103,.015),(.866,.094,.113,.013),
                (.802,.095,.105,0),(.716,.089,.101,-.004),(.635,.08,.093,0),
                (.585,.076,.085,0),(.552,.084,.083,0),(.531,.073,.072,0),
                (.5,.072,.077,0),(.47,.072,.078,0),(.44,.07,.073,0),
                (.409,.077,.074,0),(.364,.073,.078,.012),(.295,.061,.071,.012),
                (.267,.069,.072,.002),(.25,.06,.063,0),(.224,.073,.072,0),(.195,.058,.052,0)],trousers,fold=.04)
        loft(x+s*.087,[(.788,.027,.059,.005),(.772,.037,.067,.005),(.657,.035,.064,.005),
                       (.645,.026,.057,.005)],th,1,10,.5)
        loft(x+s*.091,[(.784,.038,.068,.005),(.741,.039,.07,.005)],th,0,10,.55)
        loft(x,[(.553,.048,.02,-.069),(.524,.065,.032,-.073),
                (.455,.065,.035,-.076),(.412,.047,.019,-.068)],trousers,2,12,.68)
        loft(x,[(.242,.064,.067,0),(.23,.071,.073,0),(.213,.068,.071,0),
                (.14,.06,.061,0),(.078,.06,.068,.001)],sh,3)
        loft(x,[(.134,.057,.055,-.005),(.092,.066,.094,-.03),(.074,.071,.126,-.056),
                (.049,.073,.142,-.065),(.027,.073,.141,-.065)],ft,3,14,.62)
        loft(x,[(.036,.075,.143,-.065),(.024,.077,.145,-.065),(.006,.076,.144,-.065),
                (.001,.071,.14,-.065)],ft,4,14,.61)
        if high:
            for j in range(4):
                h=.20-.014*j
                loft(x,[(h,.041,.006,-.065),(h-.006,.04,.006,-.066)],sh,6,8,.55)
            loft(x,[(.512,.05,.007,-.103),(.47,.05,.008,-.107)],trousers,1,8,.55)
    mesh=bpy.data.meshes.new('Fatigues')
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    obj=bpy.data.objects.new('Suit.High' if high else 'Suit.Low',mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=rig
    for m in mats:mesh.materials.append(m)
    for f in mesh.polygons:
        f.material_index=labels[f.vertices[0]]
        f.use_smooth=len(f.vertices)==4
    for name,*_ in layout:obj.vertex_groups.new(name=name)
    for i,grp in enumerate(groups):
        assert abs(sum(grp.values())-1)<1e-6
        for key,w in grp.items():
            if w>0:obj.vertex_groups[key].add([i],w,'REPLACE')
    obj.modifiers.new('Skin','ARMATURE').object=rig
    mesh.calc_loop_triangles()
    assert all(len(v.groups) in (1,2) for v in mesh.vertices)
    packed=[[game(v.co),game(v.normal),labels[v.index],[[g.group,round(g.weight,6)] for g in v.groups]] for v in mesh.vertices]
    indices=[i for tri in mesh.loop_triangles for i in reversed(tri.vertices)]
    obj.hide_set(not high)
    obj.hide_render=not high
    return dict(vertices=packed,indices=indices)
data=dict(layout=layout,palette=palette,low=build(False),high=build(True))
path=root/'tmp'/'partner.json'
path.write_text(json.dumps(data,separators=(',',':')))
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Team.blend'),compress=True)
print('PARTNER',bpy.app.version_string,len(layout),*[len(data[k]['indices'])//3 for k in ('low','high')],hashlib.sha256(path.read_bytes()).hexdigest())
