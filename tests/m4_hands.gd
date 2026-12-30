extends SceneTree
# Contact and continuity checks for the two Blender exports.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Rig=preload("res://reload_rig.gd")
var failures=0
var max_bend=0.
var max_rotation=0.
var max_sleeve=0.
var frames=0

func check(ok,why):
	if not ok:
		failures+=1
		if failures<=5: printerr(why)

func _initialize():
	run.call_deferred()

# Follow each thumb segment in the actual visible magazine's frame.
# Approximate the lower body with an inset box, excluding ribs and baseplate.
func check_thumb(rig,wrist,t):
	var joints=rig.hand.joints
	var base=joints.find_bone("Thumb0")
	for body in rig.clip.bodies:
		if not body.visible: continue
		var local=(rig.clip.transform*body.transform*rig.floor_grip).affine_inverse()*wrist
		var prev=local*joints.get_bone_global_pose(base).origin
		for i in [1,2,3]:
			var current=local*joints.get_bone_global_pose(base+mini(2,i))
			var tip=current*Vector3(0,0,-.021) if i==3 else current.origin
			for fraction in [.25,.5,.75,1.]:
				var p=prev.lerp(tip,fraction)
				if p.y>.005 and p.y<.10:
					check(absf(p.x)>.015 or absf(p.z)>.031,"Thumb through mag at %.3f %s"%[t,p])
			if i==3 and (is_equal_approx(t,.18) or is_equal_approx(t,.55)):
				check(tip.x>.020 and tip.x<.030 and absf(tip.z)<.026,"Thumb pad too far from side")
			prev=tip

func run():
	for high in [false,true]:
		for under in [0,1,2,3,4]:
			var g=Rules.gun(16,{"underbarrel":under})
			var model=Guns.model(root,g,false,"605f49",high)[0]
			var rig=Rig.new(model,g)
			var tris=0
			for h in [rig.hand,rig.firing]:
				check(h.joints.get_bone_count()==23,"bones")
				var mesh=h.joints.get_node("Glove")
				check(mesh.skin.get_bind_count()==23,"skin")
				tris+=mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
			check(tris<=(12000 if high else 5000),"triangle budget")
			if under==0: print("High ",high," tris ",tris)
			for empty in [true,false]:
				var before=null
				var sleeve_before=null
				for f in range(201):
					var t=f/200.
					var inserted=t>=rig.profile[1]
					rig.clip.set_feed(int(inserted),inserted or not empty)
					model.position=Guns.hip_position(g)
					model.rotation=Vector3(.048,.222,-.084)
					rig.view(model,t)
					rig.pose(t,empty,1)
					rig.align_arms(model)
					frames+=1
					var hand=rig.hand
					var wrist=hand.transform*hand.anchor
					var sleeve=(wrist.basis*Basis(hand.joints.get_bone_pose_rotation(2))).get_rotation_quaternion()
					check(wrist.is_finite(),"wrist")
					check_thumb(rig,wrist,t)
					if before!=null:
						var delta=before.basis.get_rotation_quaternion().angle_to(wrist.basis.get_rotation_quaternion())
						max_rotation=maxf(max_rotation,rad_to_deg(delta))
						max_sleeve=maxf(max_sleeve,rad_to_deg(sleeve.angle_to(sleeve_before)))
					before=wrist
					sleeve_before=sleeve
					var bend=rad_to_deg(hand.anchor.basis.z.angle_to(hand.marker.basis.z))
					max_bend=maxf(max_bend,bend)
					if f==36 or f==110:
						var local=(rig.clip.transform*rig.floor_grip).affine_inverse()*wrist
						var thumb=local*hand.joints.get_bone_global_pose(hand.joints.find_bone("Thumb1"))
						var finger=local*hand.joints.get_bone_global_pose(hand.joints.find_bone("Middle1"))
						check(thumb.origin.z>.032 and finger.origin.z<-.032,"opposing grip")
					if f==0 or f==200:
						check(hand.joints.get_bone_pose_rotation(5).is_equal_approx(hand.poses[hand.grip][5]),"return")
			var thumb_joint=rig.firing.joints.find_bone("Thumb2")
			var thumb_rest=rig.firing.joints.get_bone_global_pose(thumb_joint)
			var pad=rig.firing.anchor*thumb_rest*Vector3(0,0,-.015)
			check(pad.x<-.020 and pad.x>-.030 and pad.y<-.045 and pad.y>-.072,"right thumb grip")
			var index=rig.firing.joints.get_bone_pose_rotation(5)
			rig.align_arms(model,1.)
			check(not rig.firing.joints.get_bone_pose_rotation(5).is_equal_approx(index),"trigger")
			check(rig.firing.joints.get_bone_global_pose(thumb_joint).is_equal_approx(thumb_rest),"trigger moved thumb")
			model.free()
	check(max_sleeve<10.,"sleeve continuity")
	check(max_bend<65. and max_rotation<12.,"wrist motion")
	print("Max sleeve ",max_sleeve)
	print("Samples ",frames,", max angle ",max_bend,", max step ",max_rotation,", failures ",failures)
	quit(1 if failures>0 else 0)
