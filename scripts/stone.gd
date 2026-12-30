@tool
class_name Stone
extends StaticBody3D

@export var stone_amount: int = 1

const ROCK_SEGMENTS: int = 8

@onready var rock_visual: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	rock_visual.mesh = _build_rock_mesh()
	rock_visual.material_override = _build_rock_material()


func _build_rock_mesh() -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()

	var angle_offset: float = rng.randf_range(0.0, TAU)
	var width_scale: float = rng.randf_range(0.9, 1.15)
	var depth_scale: float = rng.randf_range(0.9, 1.15)
	var height_scale: float = rng.randf_range(0.8, 1.12)
	var bottom_center: Vector3 = Vector3(0.0, 0.015, 0.0)
	var middle_center: Vector3 = Vector3(0.0, 0.24 * height_scale, 0.0)
	var upper_center: Vector3 = Vector3(
		rng.randf_range(-0.035, 0.035), 0.43 * height_scale, rng.randf_range(-0.035, 0.035)
	)

	var bottom_ring: Array[Vector3] = _create_ring(
		rng, bottom_center.y, 0.32, width_scale, depth_scale, angle_offset
	)
	var middle_ring: Array[Vector3] = _create_ring(
		rng, middle_center.y, 0.49, width_scale, depth_scale, angle_offset
	)
	var upper_ring: Array[Vector3] = _create_ring(
		rng, upper_center.y, 0.32, width_scale, depth_scale, angle_offset
	)

	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	for segment_index: int in range(ROCK_SEGMENTS):
		var next_index: int = (segment_index + 1) % ROCK_SEGMENTS
		var face_color: Color = _random_face_color(rng)
		_add_outward_triangle(
			surface,
			bottom_ring[segment_index],
			bottom_ring[next_index],
			middle_ring[segment_index],
			face_color
		)
		_add_outward_triangle(
			surface,
			bottom_ring[next_index],
			middle_ring[next_index],
			middle_ring[segment_index],
			face_color
		)

		face_color = _random_face_color(rng)
		_add_outward_triangle(
			surface,
			middle_ring[segment_index],
			middle_ring[next_index],
			upper_ring[segment_index],
			face_color
		)
		_add_outward_triangle(
			surface,
			middle_ring[next_index],
			upper_ring[next_index],
			upper_ring[segment_index],
			face_color
		)

		_add_outward_triangle(
			surface,
			bottom_center,
			bottom_ring[segment_index],
			bottom_ring[next_index],
			Color(0.27, 0.3, 0.32, 1.0)
		)
		_add_outward_triangle(
			surface,
			upper_center,
			upper_ring[next_index],
			upper_ring[segment_index],
			_random_face_color(rng)
		)

	surface.generate_normals()
	return surface.commit()


func _create_ring(
	rng: RandomNumberGenerator,
	center_y: float,
	base_radius: float,
	width_scale: float,
	depth_scale: float,
	angle_offset: float
) -> Array[Vector3]:
	var ring: Array[Vector3] = []
	for segment_index: int in range(ROCK_SEGMENTS):
		var angle: float = angle_offset + TAU * float(segment_index) / float(ROCK_SEGMENTS)
		var radial_scale: float = rng.randf_range(0.91, 1.09)
		var x_radius: float = base_radius * width_scale * radial_scale
		var z_radius: float = base_radius * depth_scale * radial_scale
		var point_y: float = center_y + rng.randf_range(-0.025, 0.025)
		ring.append(Vector3(cos(angle) * x_radius, point_y, sin(angle) * z_radius))
	return ring


func _random_face_color(rng: RandomNumberGenerator) -> Color:
	var palette_index: int = rng.randi_range(0, 2)
	var base_color: Color = Color(0.48, 0.51, 0.52, 1.0)
	if palette_index == 1:
		base_color = Color(0.42, 0.47, 0.5, 1.0)
	elif palette_index == 2:
		base_color = Color(0.55, 0.55, 0.52, 1.0)
	var shade: float = rng.randf_range(0.9, 1.05)
	return Color(base_color.r * shade, base_color.g * shade, base_color.b * shade, 1.0)


func _add_outward_triangle(
	surface: SurfaceTool,
	first: Vector3,
	second: Vector3,
	third: Vector3,
	face_color: Color
) -> void:
	surface.set_color(face_color)
	surface.add_vertex(first)
	surface.add_vertex(second)
	surface.add_vertex(third)


func _build_rock_material() -> StandardMaterial3D:
	var rock_material: StandardMaterial3D = StandardMaterial3D.new()
	rock_material.albedo_color = Color.WHITE
	rock_material.vertex_color_use_as_albedo = true
	rock_material.roughness = 0.96
	rock_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return rock_material


func collect() -> void:
	var hud: Node = get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("add_stone"):
		hud.add_stone(stone_amount)

	print("Collected ", stone_amount, " stone!")
	queue_free()
