"""Run from repository root with Blender -b --factory-startup --python-exit-code 1 -P tools/build_m4_arms.py.
Build both LODs, then use tools/import_m4_arms.gd to pack the runtime meshes.
"""
from pathlib import Path
import math, sys, json, bpy, bmesh
from math import cos, sin, tau
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
sys.dont_write_bytecode=True
sys.path.insert(0,str(root/'tools'))
import m4_armature as rig

def game(v):
    return [round(c,7) for c in (v.x,v.z,-v.y)]

# Material name, sRGB and workshop shader tag
palette=[('Suede','615e4c',14),('Palm','484739',14),('Rubber','252a26',1),
         ('Trim','827a5b',8),('Sleeve','605f49',13),('Rib','3b3d33',8),
         ('Bezel','393d39',0),('Dial','0c1719',1),('Index','d2c49a',8)]

def glove(arm,layout,high):
    side=arm.name[-1]
    sign=1 if side=='L' else -1
    verts,faces,groups,materials=[],[],[],[]
    def loft(rows,n,mat,axis='z',shape=1.):
        # Rows contain centre, transverse radii and skin influences.
        def curve(x): return math.copysign(abs(x)**shape,x)
        base=len(verts)
        for j,(x,y,z,rx,ry,weights) in enumerate(rows):
            for k in range(n):
                a=tau*k/n
                dx,dy=rx*curve(cos(a)),ry*curve(sin(a))
                if mat==4:
                    fold=1+.069*sin(z*.072+1.6*cos(a))+.047*cos(a*3+z*.035)
                    dx*=fold
                    dy*=fold
                p=(x+dx,y+dy,z) if axis=='z' else (x,y+dx,z+dy)
                verts.append(rig.xyz(p))
                groups.append(weights)
                i=base+j*n+k
                b=base+j*n+(k+1)%n
                if j:
                    faces.append((i-n,b-n,b,i))
                    materials.append(mat)
        faces.extend([tuple(range(base+n-1,base-1,-1)),tuple(range(len(verts)-n,len(verts)))])
        materials.extend([mat,mat])
    def oval(p,r,mat,weight,n=8):
        x,y,z=p
        loft([(x,y,z+t*r[2],r[0]*f,r[1]*f,weight) for t,f in
              [(-.98,.24),(-.56,.84),(.36,.97),(.92,.44)]],n,mat,shape=.78)
    def mix(a,b,u):
        t=min(1.,max(0.,u))
        return {a:1-t,b:t}
    # Palm, heel and flexible cuff are one tapered surface.
    palm=[(0,-1,24,32,31),(0,-1,10,31,30),(0,0,0,30,29),
          (0,0,-13,28,30),(0,1,-29,26,34),(-1,1,-44,23,39),
          (-3,1,-59,21,42),(-5,1,-71,18,42),(-5,2,-79,14,39),(-5,6,-85,8,31)]
    loft([(sign*x,y,z,rx,ry,mix('Palm','Twist',(z+21)/38)) for x,y,z,rx,ry in palm],
         18 if high else 12,0,shape=.84)
    oval((sign*13,17,-32),(18,21,27),1,{'Palm':.56,'Thumb0':.44},12 if high else 8)
    # Recessed back plate and padded knuckles.
    oval((-sign*21,1,-49),(6,36,23),1,{'Palm':1},12)
    for i,(name,(y,d),sizes) in enumerate(zip(rig.digits,rig.offsets,rig.lengths)):
        oval((-sign*20,y,-d+11),(7,9,12),2,{name+'Meta':.74,name+'0':.26},8 if high else 6)
        if high:
            for z in [-44,-49]:
                oval((-sign*26,y*.83,z),(1.2,6,1.35),3,{'Palm':1},6)
    for i,name in enumerate(rig.digits+['Thumb']):
        thumb=i==4
        if thumb:
            x,y,d=sign*10,20,21
            sizes=rig.thumb_lengths
        else:
            y,d=rig.offsets[i]
            x=-sign*5
            sizes=rig.lengths[i]
        a,b,c=sizes
        r=[10.9,11.1,10.45,9.65,13.3][i]
        rows=[]
        # Rings on both sides of each hinge prevent pinching at deep flexion.
        samples=[(-10,.85),(0,1.06),(10,1.01),(a-9,.91),(a,.99),(a+8,.92),
                 (a+b-7,.85),(a+b,.88),(a+b+7,.84),(a+b+c-4,.73),(a+b+c,.39)]
        if thumb:
            # Broader thenar base, tapered first knuckle and rounded fingertip.
            samples=[(-10,1.04),(0,1.28),(10,1.25),(a-9,1.04),(a,1.0),(a+8,.89),
                     (a+b-7,.85),(a+b,.88),(a+b+7,.84),(a+b+c-5,.74),(a+b+c,.32)]
        if high: samples.extend([(a*.54,.96),(a-4,.94),(a+4,.96),(a+b+c-1,.57)])
        for k,radius in sorted(samples):
            if k<a*.5:
                weights=mix('Palm' if thumb else name+'Meta',name+'0',.5+k/20)
            elif k<a+.5*b: weights=mix(name+'0',name+'1',.5+(k-a)/18)
            else: weights=mix(name+'1',name+'2',.5+(k-a-b)/14)
            rows.append((x,y,-d-k,r*radius,r*radius*.93,weights))
        loft(rows,10 if high else 8,0,shape=.86)
        for j,(begin,length) in enumerate([(0,a),(a,b),(a+b,c)]):
            if not high and j>0: continue
            oval((x-sign*r*(.88-.07*j),y,-d-begin-length*.53),
                 (2.1,r*.71,length*.34),2 if j==0 else 1,{name+str(j):1},8 if high else 5)
    # Long sleeve tapers towards the wrist. The twist helper only carries
    # the distal fabric, leaving the proximal sleeve free to track the elbow.
    rows=[]
    for j in range(31 if high else 15):
        u=j/(30 if high else 14)
        z=67+u*591
        r=44+23*(u**.63)+5*sin(u*math.pi)
        rows.append((0,0,z,r,.94*r,mix('Twist','Forearm',(z-64)/125)))
    loft(rows,16 if high else 12,4)
    loft([(0,0,z,r,r*.97,{'Twist':1}) for z,r in
          [(-6,29),(5,34),(20,38),(24,40),(56,41),(62,40),(75,46),(86,47)]],16 if high else 10,1)
    for z,r,w,m in [(71,47,10,5),(38,42,15,2)]+([(23,41,2,3),(57,42,2,3),(76,48,2,2)] if high else []):
        loft([(0,0,z+t*w,r*f,r*f,{'Twist':1}) for t,f in [(-1,.93),(-.8,1),(.8,1),(1,.93)]],
             18 if high else 10,m)
    if side=='L':
        for x,r,mat in [(-40,22,6),(-45,19,7)]:
            loft([(x+l,0,38,r*f,r*f,{'Twist':1}) for l,f in [(-3,.91),(-2,1),(4,1)]],20 if high else 12,mat,'x')
        for k in range(12 if high else 4):
            t=tau*k/(12 if high else 4)
            oval((-48.2,15*cos(t),38+15*sin(t)),(.8,1.25,1.25),8,{'Twist':1},5)
        for y,z,ry,rz in [(0,33,1.1,6),(4,38,5,1.2)]:
            oval((-48.2,y,z),(.8,ry,rz),8,{'Twist':1},5)
    mesh=bpy.data.meshes.new('Glove.'+side)
    mesh.from_pydata(verts,[],faces)
    for name,color,tag in palette:
        mat=bpy.data.materials.get(name) or bpy.data.materials.new(name)
        mat.diffuse_color=[(int(color[i:i+2],16)/255)**2.2 for i in [0,2,4]]+[1.]
        mesh.materials.append(mat)
    for poly,mat in zip(mesh.polygons,materials):
        poly.material_index=mat
        poly.use_smooth=True
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    obj=bpy.data.objects.new(mesh.name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=arm
    ids={}
    for i,(name,_,_) in enumerate(layout):
        ids[name]=i
        obj.vertex_groups.new(name=name)
    for i,weights in enumerate(groups):
        assert abs(sum(weights.values())-1)<1e-5
        for name,value in weights.items():
            if value: obj.vertex_groups[name].add([i],value,'REPLACE')
    obj.modifiers.new('Skin','ARMATURE').object=arm
    mesh.calc_loop_triangles()
    # Export bind-space vertices and actual Blender group weights in Godot axes.
    mat_ids={v:poly.material_index for poly in mesh.polygons for v in poly.vertices}
    packed=[]
    for v in mesh.vertices:
        weights=[(ids[obj.vertex_groups[g.group].name],round(g.weight,6)) for g in v.groups]
        assert len(weights)<=4
        packed.append([game(v.co),game(v.normal),mat_ids[v.index],weights])
    indices=[i for tri in mesh.loop_triangles for i in reversed(tri.vertices)]
    print(side,'high' if high else 'low',len(indices)//3,'triangles')
    return dict(layout=layout,vertices=packed,indices=indices)

def build(high):
    pair=rig.make_pair()
    output={'palette':palette,'poses':{},'arms':[glove(a,l,high) for a,l in pair]}
    for frame,label in enumerate(rig.poses,2):
        bpy.context.scene.frame_set(frame)
        quats=[]
        for arm,layout in pair:
            row=[]
            for name,_,_ in layout:
                bone=arm.pose.bones[name]
                orient=bone.bone.matrix_local.to_quaternion()
                q=orient@bone.rotation_quaternion@orient.inverted()
                row.append(game(q)+[round(q.w,7)])
            quats.append(row)
        output['poses'][label]=quats
    dest=root/'tmp'
    dest.mkdir(exist_ok=True)
    (dest/('fp_high.json' if high else 'fp_low.json')).write_text(json.dumps(output,separators=(',',':')))
    if high:
        bpy.context.scene.frame_set(4)
        bpy.context.preferences.filepaths.save_version=0
        path=root/'output'/'M4A1-Rig'
        path.mkdir(exist_ok=True,parents=True)
        bpy.ops.wm.save_as_mainfile(filepath=str(path/'M4A1-Arme.blend'),compress=True)

build(False)
build(True)
