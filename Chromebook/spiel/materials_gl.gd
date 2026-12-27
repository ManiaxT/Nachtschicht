extends RefCounted

# OpenGL stellt nur einen kleinen Puffer für Instanzparameter bereit.
# Variationen bekommen daher ihr eigenes Material, das Mesh bleibt geteilt.
static func apply(node: MeshInstance3D, parameter: StringName, value: Variant) -> void:
	if node.material_override == null:
		node.material_override = node.get_active_material(0).duplicate()
	node.material_override.set_shader_parameter(parameter, value)
