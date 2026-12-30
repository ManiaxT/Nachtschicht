"""Blender 4.5. Two wrist-local skeletons and the M4 contact poses, metres."""
import bpy, json, math
from mathutils import Vector, Quaternion
from math import radians as rad

def xyz(v):
    x,y,z=v
    return Vector((x,-z,y))*.001

# In the glove's neutral frame fingers point towards -Z, then curl inwards.
# Flexion at the base, middle and tip for the four fingers.
poses={
    'loose': [[16,23,11],[21,29,12],[26,33,16],[31,39,19]],
    'support': [[6,32,31],[10,45,43],[13,50,45],[16,57,42]],
    'box': [[56,54,35],[57,57,38],[58,59,39],[56,33,22]],
    'lever': [[56,80,40],[61,86,44],[70,92,50],[73,94,52]],
    'post': [[52,72,43],[54,74,45],[55,75,47],[58,76,45]],
    # Pistol brace, slide pull, shell pinch, wide box support and narrow magazines.
    'brace': [[43,57,38],[46,62,38],[49,63,38],[54,59,32]],
    'rack': [[22,49,33],[24,54,38],[26,57,39],[32,58,32]],
    'shell': [[33,58,34],[39,60,35],[48,65,41],[54,69,42]],
    'tray': [[7,23,15],[9,27,17],[12,31,20],[16,34,23]],
    'narrow': [[52,68,43],[54,71,44],[56,72,48],[58,59,32]],
    'trigger': [[7,48,36],[46,63,38],[49,67,39],[57,48,30]],
}
poses['clear']=poses['loose']
# Direction of each thumb segment in wrist space. Carry the local frame down
# the chain to keep the thumb pad facing the grip as the saddle joint turns.
thumb_lengths=(34,27,21)
thumbs={
    'loose':   [(21,20,-18),(9,9,-24),(-1,1,-21)],
    'support': [(24,18,-16),(16,13,-18),(8,11,-16)],
    'clear':   [(26,12,19),(25,9,7),(20,4,-4)],
    'box':     [(30,9,15),(22,7,-14),(1,3,-21)],
    'lever':   [(31,11,-4),(14,9,-21),(-5,5,-20)],
    'post':    [(33,8,-2),(18,9,-18),(1,2,-21)],
    'brace':   [(5,27,-20),(5,11,-24),(1,4,-21)],
    'rack':    [(20,20,-18),(13,14,-19),(6,3,-20)],
    'shell':   [(23,18,-17),(12,4,-24),(5,-9,-18)],
    'tray':    [(27,18,-12),(16,14,-16),(9,9,-17)],
    'narrow':  [(31,8,11),(20,6,-17),(-2,1,-21)],
    'trigger': [(31,15,0),(19,5,-19),(1,-6,-20)],
}
digits=['Index','Middle','Ring','Little']
lengths=[[40,24,17],[44,26,18],[41,25,17],[34,20,16]]
offsets=[(32,79),(10,83),(-11,79),(-31,71)]

def skeleton(side):
    sign=1 if side=='L' else -1
    data=bpy.data.armatures.new('Arm.'+side)
    arm=bpy.data.objects.new('FP.'+side,data)
    bpy.context.collection.objects.link(arm)
    arm.location.x=-.17*sign
    bpy.context.view_layer.objects.active=arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    layout=[]
    def bone(name,parent,h,t):
        b=data.edit_bones.new(name)
        b.head,b.tail=xyz(h),xyz(t)
        if parent: b.parent=data.edit_bones[parent]
        layout.append([name,parent,h])
    bone('Wrist','',[0,0,0],[0,0,-18])
    bone('Forearm','Wrist',[0,0,0],[0,0,285])
    bone('Twist','Wrist',[0,0,0],[0,0,110])
    bone('Palm','Wrist',[0,0,0],[0,0,-49])
    for name,(y,d),sizes in zip(digits,offsets,lengths):
        pt=[-sign*5,y,-d]
        bone(name+'Meta','Palm',[0,y*.38,-19],pt)
        parent=name+'Meta'
        for i,size in enumerate(sizes):
            tip=[pt[0],y,pt[2]-size]
            bone(name+str(i),parent,pt,tip)
            parent=name+str(i)
            pt=tip
    pt=[sign*10,20,-21]
    for i,size in enumerate(thumb_lengths):
        tip=[pt[0],pt[1],pt[2]-size]
        bone('Thumb'+str(i),'Palm' if not i else 'Thumb'+str(i-1),pt,tip)
        pt=tip
    bpy.ops.object.mode_set(mode='OBJECT')
    for f,(label,rows) in enumerate(poses.items(),2):
        for i,name in enumerate(digits+['Thumb']):
            previous=Quaternion()
            for j in range(3):
                p=arm.pose.bones[name+str(j)]
                orient=p.bone.matrix_local.to_quaternion()
                if name=='Thumb':
                    x,y,z=thumbs[label][j]
                    direction=xyz((sign*x,y,z)).normalized()
                    rotation=(previous@Vector((0,1,0))).rotation_difference(direction)
                    q=previous.inverted()@rotation@previous
                    previous=rotation@previous
                else:
                    q=Quaternion((0,0,1),-sign*rad(rows[i][j]))
                p.rotation_quaternion=orient.inverted()@q@orient
                p.keyframe_insert('rotation_quaternion',frame=f)
        if side=='L': bpy.context.scene.timeline_markers.new(label,frame=f)
    arm.select_set(False)
    return arm,layout

def make_pair():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    pair=[skeleton(s) for s in 'LR']
    bpy.context.scene.frame_start=2
    bpy.context.scene.frame_end=len(poses)+1
    bpy.context.scene.frame_set(3)
    assert sum(len(a.data.bones) for a,_ in pair)==46
    return pair

if __name__=='__main__':
    pair=make_pair()
    result={}
    for arm,layout in pair:
        result[arm.name]=[len(arm.data.bones),len(arm.animation_data.action.fcurves)]
    for frame,label in enumerate(poses,2):
        bpy.context.scene.frame_set(frame)
        result[label]=[[round(c*1000,3) for c in pair[0][0].pose.bones[n+'2'].tail] for n in digits+['Thumb']]
    bpy.ops.wm.save_as_mainfile(filepath=bpy.path.abspath('//M4-Armature.blend'))
    print('M4_RIG_RESULT',json.dumps(result))
