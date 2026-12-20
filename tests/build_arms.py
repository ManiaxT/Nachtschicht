"""Blender 4.5 --background --factory-startup --python tests/build_arms.py"""
import bpy
from math import sin, cos, pi, exp
from pathlib import Path

bpy.ops.wm.read_factory_settings(use_empty=True)
for side, sign in [('Left', -1), ('Right', 1)]:
    bpy.ops.object.armature_add(enter_editmode=True)
    rig = bpy.context.object
    rig.name = side
    root = rig.data.edit_bones[0]
    root.name = 'Wrist'
    root.tail = (0, -.10, 0)
    bone = rig.data.edit_bones.new('Forearm')
    bone.parent = root
    bone.head, bone.tail = root.tail, (0, -.72, 0)
    bpy.ops.object.mode_set(mode='OBJECT')
    vertices, faces, panels = [], [], []
    for j in range(73):
        t = j / 72
        for k in range(32):
            a = pi*k/16
            r = .042 + .024*sin(2.5*t) + .008*sin(pi*t)**2
            r += .0038*sin(41*t+2*sin(a+1.6*t)) + .002*cos(3*a+16*t)
            r += .005*exp(-((t-.05)/.018)**2)
            if k in (3, 12, 21):
                r += .0016
            vertices.append((r*cos(a)+sign*.009*t, -.07-.65*t, r*.90*sin(a)))
            if j:
                i=(j-1)*32+k
                n=(j-1)*32+(k+1)%32
                faces.append((i,n,n+32,i+32))
                panels.append(1 if k in (3,12,21) or j in (3,6) else 0)
    mesh=bpy.data.meshes.new(side+'Sleeve')
    mesh.from_pydata(vertices,[],faces)
    obj=bpy.data.objects.new(side+'Sleeve',mesh)
    bpy.context.collection.objects.link(obj)
    for name,color in [('Canvas',(.12,.115,.076,1)),('Welt',(.05,.047,.03,1))]:
        mat=bpy.data.materials.new(name)
        mat.diffuse_color=color
        mat.roughness=.82
        mesh.materials.append(mat)
    for poly,material in zip(mesh.polygons,panels):
        poly.material_index=material
        poly.use_smooth=True
    obj.parent=rig
    obj.modifiers.new('Bind','ARMATURE').object=rig
    for part in ['Wrist','Forearm']:
        group=obj.vertex_groups.new(name=part)
        for i,v in enumerate(vertices):
            w=max(0,min(1,(-v[1]-.08)/.10))
            group.add([i], w if part=='Forearm' else 1-w, 'REPLACE')
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).with_name('arms.glb')), export_animations=False)
