extends RefCounted

const UP=Vector3.UP
const RIDGE=preload("res://ridge.gdshader")
const FIR=preload("res://fir.gdshader")
const SEGMENTS=480
const STEPS=14
static var panorama=[]
var forest=[[],[],[],[],[],[]]
static var branches=[]

func plant(p,h):
	var variant=posmod(roundi(p.x*19+p.z*31),4)
	if h>8.0: variant=4+variant%2
	var basis=Basis(UP,p.x*7.9+p.z*0.88)*Basis.from_scale(Vector3.ONE*h)
	forest[variant].append(Transform3D(basis,p))

# Four reusable trees. Each bough has a snow-bearing spine and smaller
# drooping sprays with independent directions, lengths and needle tips.
func spray(tool,root,heading,reach,drop,width,snow):
	var across=heading.cross(UP)
	var mid=root+heading*reach*0.49-UP*drop*0.27
	var end=root+heading*reach-UP*drop*0.91
	var tip=end+heading*reach*0.09+UP*reach*0.047
	var left=mid+across*width-UP*width*0.49
	var right=mid-across*width-UP*width*0.41
	var pts=[root,mid,left,right,end,tip]
	var depth=[0.23,snow,0.12,0.14,snow*0.87,0.12]
	for i in [0,2,1,0,1,3,1,2,4,1,4,3,4,2,5,4,5,3]:
		tool.set_uv(Vector2(depth[i],root.y))
		tool.add_vertex(pts[i])

func fir_mesh(index):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var r=RandomNumberGenerator.new()
	r.seed=4329+index
	for tier in 14:
		var ratio=tier/14.0
		var radius=(0.226-0.184*ratio)*r.randf_range(0.93,1.09)
		var count=(8 if index>=4 else 11)-tier/4
		for j in count:
			var a=TAU*(j+r.randf_range(-0.2,0.2))/count+tier*2.31
			var out=Vector3(cos(a),0,sin(a))
			var root=UP*(0.255+tier*0.055+r.randf_range(-0.018,0.018))
			var reach=radius*r.randf_range(0.67,1.07)
			var drop=r.randf_range(0.31,0.68)*reach+ratio*.042
			var snow=r.randf_range(0.66,1.22)
			spray(tool,root,out,reach,drop,reach*(.32 if index>=4 else .225),snow)
			for k in [-1,1]:
				for n in ([0,2] if index>=4 else [0,1,2]):
					var f=0.18+0.232*n+r.randf_range(-0.044,0.044)
					var dir=out.rotated(UP,k*r.randf_range(0.38,0.92))
					var base=root+out*reach*f-UP*drop*f*f
					var size=reach*(0.75-0.54*f)*r.randf_range(0.83,1.15)
					spray(tool,base,dir,size,drop*(0.95-0.58*f),size*0.32,snow*r.randf_range(0.7,1.25))
	for n in 11:
		spray(tool,UP*1.012,Vector3.RIGHT.rotated(UP,n*2.4),0.041,0.090,0.018,1.16)
	tool.generate_normals()
	return tool.commit()

func finish(yard):
	var mat=ShaderMaterial.new()
	mat.shader=FIR
	mat.set_shader_parameter("grain",yard.paint)
	for index in forest.size():
		if index>=branches.size(): branches.append(fir_mesh(index))
		# Distant trees are split into quadrants so the renderer can cull whole stands.
		if index<4:
			draw_group(yard,mat,index,forest[index])
		else:
			var groups=[[],[],[],[]]
			for transform in forest[index]:
				var p=transform.origin
				groups[int(p.x>21.)+int(p.z>21.)*2].append(transform)
			for group in groups:
				if not group.is_empty(): draw_group(yard,mat,index,group)
	mountains(yard)

func draw_group(yard,mat,index,instances):
	var trees=MultiMesh.new()
	trees.transform_format=MultiMesh.TRANSFORM_3D
	trees.mesh=branches[index]
	trees.instance_count=instances.size()
	for n in trees.instance_count: trees.set_instance_transform(n,instances[n])
	var draw=MultiMeshInstance3D.new()
	draw.multimesh=trees
	draw.material_override=mat
	if index>=4: draw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	yard.add_child(draw)

# Rings extend below the parapets so the valley is closed from every balcony.
func build_range(segments=SEGMENTS,steps=STEPS):
	var sectors=[]
	var noise=FastNoiseLite.new()
	noise.seed=7052
	noise.frequency=0.026
	noise.fractal_octaves=5
	noise.fractal_gain=0.54
	var center=Vector3(14,0,21)
	var per_sector=segments/8
	for sec in 8:
		var ridges=SurfaceTool.new()
		ridges.begin(Mesh.PRIMITIVE_TRIANGLES)
		var stride=steps+1
		var start_seg=sec*per_sector
		for tier in 3:
			var tbase=tier*(per_sector+1)*stride
			for k in per_sector+1:
				var n=(start_seg+k)%segments
				var a=n*TAU/segments
				var dir=Vector3(cos(a),0,sin(a))
				# Asymmetric summits, separated by saddles. Keep the foothills below the peaks.
				var point=dir*(188.+tier*106.)
				var summit=0.
				for j in 17:
					var angle=(j+.26*sin(j*13.9+tier))*TAU/17.+tier*.21
					var offset=wrapf(a-angle,-PI,PI)
					var slope=(3.4 if offset<0 else 6.1)+sin(j*3.3+tier)
					summit=maxf(summit,(1.-absf(offset)*slope)*(.71+.29*sin(j*41.7+tier*5.)))
				var profile=noise.get_noise_2d(point.x,point.z)
				var h=[21.,39.,75.][tier]+[20.,60.,87.][tier]*summit+profile*(12.+tier*10.)
				for i in stride:
					var f=i/float(steps)
					var shear=noise.get_noise_3d(point.x,point.z,f*47.)
					var fold=noise.get_noise_3d(point.z*3.6,point.x*3.6,f*66.)
					var dist=174.+87.*tier+(46.+tier*19.)*f+shear*30.+fold*9.
					var alt=lerpf(-20.,h,f)+fold*6.+shear*5.+profile*7.
					ridges.set_uv(Vector2(f,tier*.5))
					ridges.add_vertex(center+dir*dist+UP*alt)
					if k==per_sector or i==steps: continue
					var b=tbase+k*stride+i
					var c=tbase+(k+1)*stride+i
					for v in [b,c,b+1,c,c+1,b+1]: ridges.add_index(v)
		ridges.generate_normals()
		sectors.append(ridges.commit())
	return sectors

func mountains(yard):
	if panorama.is_empty(): panorama=build_range()
	var rock=ShaderMaterial.new()
	rock.shader=RIDGE
	rock.set_shader_parameter("strata",yard.paint)
	for sector_mesh in panorama:
		var far_range=MeshInstance3D.new()
		far_range.mesh=sector_mesh
		far_range.material_override=rock
		far_range.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		yard.add_child(far_range)
