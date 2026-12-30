"""Rebuild the M4A1 game art with Blender -b --factory-startup --python-exit-code 1 -P tools/build_m4_shell.py.
Run in a fresh Blender session. This generator replaces the scene.
"""
import bpy,bmesh
if not bpy.app.background:
    raise SystemExit("Run in background mode only")
D=bpy.data
for o in list(D.objects):
    D.objects.remove(o,do_unlink=True)
C=bpy.context
counts=dict(rear=0,front=0,body=0)
S,B,K,R,G,I="sand bronze black rubber gold ink".split()

def part(t,p,w,b,y=0,ax=False):
    m=D.meshes.new(t)
    o=D.objects.new(g+"_"+t,m)
    C.scene.collection.objects.link(o)
    o["tone"]=t
    n=len(p)
    v=[(h,x,z) if ax else (x,h,z)
       for h in (y-w,y+w) for x,z in p]
    f=[list(range(n)),list(range(n,2*n))]
    for i in range(n):
        j=(i+1)%n
        f.append([i,j,j+n,i+n])
    m.from_pydata(v,[],f)
    bm=bmesh.new()
    bm.from_mesh(m)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    for a in bm.faces:
        a.smooth=True
    bm.to_mesh(m)
    bm.clear()
    C.view_layer.objects.active=o
    a=o.modifiers.new("edge","BEVEL")
    a.width=b
    a.segments=1 if b < .9 else 2
    a.limit_method='NONE'
    o.modifiers.new("normal","WEIGHTED_NORMAL").weight=75
    for a in list(o.modifiers):
        bpy.ops.object.modifier_apply(modifier=a.name)
    bm.from_mesh(m)
    assert all(e.is_manifold for e in bm.edges)
    bm.free()
    m.calc_loop_triangles()
    counts[g]+=len(m.loop_triangles)

def bar(t,x,u,z,h,w,b,y=0,d=0):
    part(t,[(x,z),(u,z),(u+d,h),(x+d,h)],w,b,y)

g="rear"
part(S,[(78,15),(94,22),(223,22),(255,15),(258,-18),
        (212,-23),(102,-23),(78,-17)],17,3)
part(B,[(101,-18),(138,-19),(253,-72),(255,-96),
        (232,-89),(113,-33)],12,2.7)
part(S,[(228,10),(263,13),(271,-97),(243,-94),
        (230,-77),(235,-47)],16,3)
part(K,[(255,16),(267,17),(277,-99),(259,-97)],18,2)
part(R,[(264,18),(282,15),(279,-37),(284,-95),
        (278,-100),(270,-100)],20,2.3)
for i,x in enumerate([281,280,279,281,284]):
    z=10-24*i
    bar(R,x-7,x+3,z-10,z,21,1.6)
for s in (-1,1):
    part(B,[(90,9),(109,17),(221,17),(246,10),
            (237,-12),(116,-17),(90,-10)],2,1.5,17*s)
    part(S,[(99,8),(112,14),(217,14),(234,9),
            (222,-3),(114,-8)],1.6,1.1,19*s)
    bar(I,119,199,0,6,1,.8,20.4*s,6)
    bar(G,207,214,1,7,.8,.55,20.5*s,5)
    part(K,[(239,-22),(254,-19),(259,-77),
            (244,-70)],1.6,1.2,16*s)

# Matte inset on the top, intentionally below the original sight line.
part(R,[(98,21),(102,23.5),(211,23.5),(217,21)],12,.85)

g="front"
def shell(t,x,u,w,l,h,b):
    part(t,[(-w,l+8),(8-w,l),(w-8,l),(w,l+8),
            (w,h-10),(w-10,h),(10-w,h),(-w,h-10)],
         (u-x)/2,b,(x+u)/2,True)
shell(S,-498,-290,21.95,-16,38,2)
shell(K,-500,-485,25,-18,37,2)
shell(B,-489,-480,26,-17,36,1.5)
shell(B,-314,-300,25,-17,37,2)
bar(K,-485,-307,-21,-13,13,1.6)
for i in range(4):
    x=-471+41*i
    bar(R,x,x+24,-23,-19,14,1)
for s in (-1,1):
    part(B,[(-482,0),(-474,-8),(-327,-8),(-312,4),
            (-312,22),(-322,28),(-474,28),(-482,20)],2,1.5,22*s)
    bar(I,-472,-334,-3,10,1.4,1,24*s,10)
    for i in range(3):
        x=-451+43*i
        bar(S,x,x+6,-5,12,1.6,1,25*s,12)
    for i in range(3):
        x=-471+47*i
        bar(K,x,x+34,15,23,1,.85,24*s,6)
    bar(G,-328,-320,15,22,.9,.6,24*s)

g="body"
part("slate",[(-296,4),(6,4),(6,36),(-5,44),
              (-288,44),(-296,36)],23,2)
part("steel",[(-296,4.2),(4,4.2),(4,-25),(-6,-32),
              (-185,-32),(-200,-46),(-264,-46),
              (-282,-32),(-296,-30)],22,2)
for s in (-1,1):
    bar("steel",-280,-216,12,31,1.5,1.2,23*s)
    # Three slashes repeat the diagonal shapes on the side panels.
    for i in range(3):
        x=-271+10*i
        bar(G if i==0 else "slate",x,x+5,16,27,.56,.4,24.55*s,5)
print(counts,sum(counts.values()))


# Vertex AO is baked within each rigid assembly, never across animated joints.
from pathlib import Path
from math import cos, sin, sqrt
from mathutils import Vector
from mathutils.bvhtree import BVHTree

palette = {
    'sand': ('9c8260', 1), 'bronze': ('66513b', 1), 'rubber': ('24282a', 1),
    'black': ('242c32', 0), 'ink': ('151a1e', 1), 'slate': ('465361', 0),
    'steel': ('323c45', 0), 'gold': ('c8a05b', 2)
}
root = Path(__file__).resolve().parents[1]
dst = root / 'Nachtschicht/m4_shell_data.gd'
scene = root / 'output/M4A1/M4A1-Huelle.blend'
scene.parent.mkdir(parents=True, exist_ok=True)
for key, (color, kind) in palette.items():
    material = D.materials.new(key)
    material.diffuse_color = [pow(v / 255, 2.2) for v in bytes.fromhex(color)] + [1.]
    material.roughness = .62 if kind == 1 else .36
    material.metallic = .0 if kind == 1 else .72
    for obj in C.scene.objects:
        if obj["tone"] == key:
            obj.data.materials.append(material)

def visibility(tree, p, n):
    # Cosine-weighted hemisphere, radius limited to neighbouring relief.
    q = n.to_track_quat('Z', 'Y')
    value = 0.
    for i in range(32):
        r = sqrt((i+.5)/32)
        a = i * 2.39996323
        d = q @ Vector((r*cos(a), r*sin(a), sqrt(1-r*r)))
        dist = tree.ray_cast(p+n*.04, d, 13.)[3]
        if dist is not None:
            value += 1.-dist/13.
    return round(255*(1.-.39*value/32))

def export(group, stream):
    objects = sorted((o for o in C.scene.objects if o.name.startswith(group+'_')),key=lambda o:o.name)
    points, faces = [], []
    for obj in objects:
        mesh = obj.data
        mesh.calc_loop_triangles()
        faces.extend(tuple(len(points)+i for i in f.vertices) for f in mesh.loop_triangles)
        points.extend(v.co for v in mesh.vertices)
    tree = BVHTree.FromPolygons(points, faces, all_triangles=True)
    stream.write('const '+group.upper()+' = [\n')
    for obj in objects:
        mesh = obj.data
        unique, data, indices = {}, [], []
        for f in mesh.loop_triangles:
            # Blender X,Y,Z -> Godot Z,X,Y, clockwise front faces.
            for j in reversed(f.loops):
                p = mesh.vertices[mesh.loops[j].vertex_index].co
                n = mesh.corner_normals[j].vector.normalized()
                assert n.length > .99
                key = tuple(round(v*100) for v in (p.y,p.z,p.x)) + tuple(round(v*32767) for v in (n.y,n.z,n.x))
                if key not in unique:
                    unique[key]=len(unique)
                    data.extend((*key,visibility(tree,p,n)))
                indices.append(unique[key])
        color, kind=palette[obj['tone']]
        stream.write('["'+color+'",'+str(kind)+',['+','.join(map(str,data))+'],['+','.join(map(str,indices))+']],\n')
    stream.write(']\n')
    print(group,len(faces),'triangles')
with dst.open('w') as stream:
    stream.write('# Generated by tools/build_m4_shell.py. Position, split normal, ambient visibility.\nextends RefCounted\n')
    for group in counts:
        export(group,stream)
for area in C.screen.areas if C.screen else []:
    if area.type == 'VIEW_3D':
        area.spaces.active.region_3d.view_distance = 1050
        area.spaces.active.region_3d.view_location = (-100,0,0)
        area.spaces.active.clip_end = 5000
        area.spaces.active.shading.color_type = 'MATERIAL'
C.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(scene),compress=True)
