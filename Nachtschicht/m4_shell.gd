extends RefCounted

# Join the Blender exterior to the existing batches. Preserve workshop material
# IDs in UV.x for the editor, camos and PaP. No extra nodes or draw calls.
const Data=preload("res://m4_shell_data.gd")

static func append_group(m,group):
	for piece in group:
		var color=Color(piece[0])
		var verts=piece[2]
		var first=m.verts.size()
		m.tag=Vector2(piece[1],0.)
		for i in range(0,verts.size(),7):
			m.tint=Color(color,verts[i+6]/255.)
			m.vertex(Vector3(verts[i],verts[i+1],verts[i+2])*.00001,
				Vector3(verts[i+3],verts[i+4],verts[i+5]).normalized())
		for index in piece[3]: m.indices.append(first+index)

static func frame(m):
	append_group(m,Data.BODY)
	append_group(m,Data.FRONT)

static func stock(m):
	append_group(m,Data.REAR)

# Reserve the 4..5 interval in UV.y for this weapon's quieter finish.
static func finish(m):
	for i in m.tags.size():
		m.tags[i].y+=4.
