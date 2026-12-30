extends Node3D

@export var stone_scene: PackedScene
@export var tree_scene: PackedScene
@export var wolf_scene: PackedScene
@export var wolves_at_night: int = 3

var wolves_active = false
var spawned_wolves: Array[Node3D] = []

# DAY AND NIGHT SETTINGS
@export var day_length_minutes: float = 4.0

var time_of_day: float = 8.0
var rng = RandomNumberGenerator.new()
var world_seed: int = 0
var destroyed_world_objects: Array = []
var world_environment: Environment
var sky_material: ProceduralSkyMaterial
var clock_label: Label

@onready var sun = $Sun


func _ready():
	create_environment()
	create_clock()

	if SaveManager.load_on_start:
		SaveManager.load_on_start = false
		SaveManager.load_game()
	else:
		rng.randomize()
		world_seed = rng.seed

		create_forest()
		create_rocks()
		create_bushes()
		create_grass()
		create_flowers()

		update_day_night()


func create_grass() -> void:
	var grass_mesh: ArrayMesh = _build_grass_tuft_mesh()
	var grass_material: StandardMaterial3D = StandardMaterial3D.new()
	grass_material.albedo_color = Color.WHITE
	grass_material.vertex_color_use_as_albedo = true
	grass_material.roughness = 1.0
	grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	grass_material.emission_enabled = true
	grass_material.emission = Color(0.07, 0.12, 0.035, 1.0)
	grass_material.emission_energy_multiplier = 0.2

	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = grass_mesh
	multimesh.instance_count = 3000

	for instance_index: int in range(multimesh.instance_count):
		var x_position: float = rng.randf_range(-48.0, 48.0)
		var z_position: float = rng.randf_range(-48.0, 48.0)
		var height_scale: float = rng.randf_range(0.65, 1.25)
		var width_scale: float = rng.randf_range(0.75, 1.3)
		var angle: float = rng.randf_range(0.0, TAU)
		var grass_basis: Basis = Basis(Vector3.UP, angle).scaled(
			Vector3(width_scale, height_scale, width_scale)
		)
		var spawn_position: Vector3 = Vector3(x_position, 0.0, z_position)
		multimesh.set_instance_transform(
			instance_index, Transform3D(grass_basis, spawn_position)
		)

	var grass_instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	grass_instance.add_to_group("saved_world_object")
	grass_instance.multimesh = multimesh
	grass_instance.material_override = grass_material
	add_child(grass_instance)


func _build_grass_tuft_mesh() -> ArrayMesh:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var base_color: Color = Color(0.12, 0.3, 0.045, 1.0)
	var middle_color: Color = Color(0.23, 0.49, 0.09, 1.0)
	var tip_color: Color = Color(0.4, 0.62, 0.16, 1.0)

	for blade_index: int in range(3):
		var blade_angle: float = float(blade_index) * PI / 3.0
		var blade_basis: Basis = Basis(Vector3.UP, blade_angle)
		var base_left: Vector3 = blade_basis * Vector3(-0.055, 0.0, 0.0)
		var base_right: Vector3 = blade_basis * Vector3(0.055, 0.0, 0.0)
		var middle_left: Vector3 = blade_basis * Vector3(-0.04, 0.35, 0.025)
		var middle_right: Vector3 = blade_basis * Vector3(0.04, 0.35, 0.025)
		var blade_tip: Vector3 = blade_basis * Vector3(0.0, 0.7, 0.09)

		_add_grass_triangle(
			surface, base_left, base_color, base_right, base_color, middle_left, middle_color
		)
		_add_grass_triangle(
			surface, base_right, base_color, middle_right, middle_color, middle_left, middle_color
		)
		_add_grass_triangle(
			surface, middle_left, middle_color, middle_right, middle_color, blade_tip, tip_color
		)

	surface.generate_normals()
	return surface.commit()


func _add_grass_triangle(
	surface: SurfaceTool,
	first_vertex: Vector3,
	first_color: Color,
	second_vertex: Vector3,
	second_color: Color,
	third_vertex: Vector3,
	third_color: Color
) -> void:
	surface.set_color(first_color)
	surface.add_vertex(first_vertex)
	surface.set_color(second_color)
	surface.add_vertex(second_vertex)
	surface.set_color(third_color)
	surface.add_vertex(third_vertex)


func create_flowers() -> void:
	var flower_colors: Array[Color] = [
		Color(0.95, 0.16, 0.2, 1.0),
		Color(1.0, 0.72, 0.08, 1.0),
		Color(0.62, 0.27, 0.88, 1.0),
		Color(0.97, 0.92, 0.78, 1.0),
		Color(0.96, 0.36, 0.62, 1.0)
	]

	var stem_material: StandardMaterial3D = StandardMaterial3D.new()
	stem_material.albedo_color = Color(0.1, 0.34, 0.055, 1.0)
	stem_material.roughness = 1.0

	var leaf_material: StandardMaterial3D = StandardMaterial3D.new()
	leaf_material.albedo_color = Color(0.16, 0.43, 0.075, 1.0)
	leaf_material.roughness = 1.0

	var leaf_mesh: SphereMesh = SphereMesh.new()
	leaf_mesh.radius = 0.12
	leaf_mesh.height = 0.12
	leaf_mesh.radial_segments = 10
	leaf_mesh.rings = 5

	var petal_mesh: SphereMesh = SphereMesh.new()
	petal_mesh.radius = 0.1
	petal_mesh.height = 0.12
	petal_mesh.radial_segments = 10
	petal_mesh.rings = 5

	var center_mesh: SphereMesh = SphereMesh.new()
	center_mesh.radius = 0.055
	center_mesh.height = 0.08
	center_mesh.radial_segments = 10
	center_mesh.rings = 5

	var center_material: StandardMaterial3D = StandardMaterial3D.new()
	center_material.albedo_color = Color(1.0, 0.66, 0.055, 1.0)
	center_material.roughness = 0.8

	var flower_patch_count: int = 18
	var flowers_per_patch: int = 7
	var flower_patches: Array[Vector2] = []
	for patch_index: int in range(flower_patch_count):
		flower_patches.append(
			Vector2(rng.randf_range(-42.0, 42.0), rng.randf_range(-42.0, 42.0))
		)

	for flower_index: int in range(flower_patch_count * flowers_per_patch):
		var flower: Node3D = Node3D.new()
		flower.add_to_group("saved_world_object")
		flower.name = "Flower_%03d" % flower_index
		var flower_patch_index: int = flower_index % flower_patch_count
		var patch_center: Vector2 = flower_patches[flower_patch_index]
		var patch_angle: float = rng.randf_range(0.0, TAU)
		var patch_radius: float = rng.randf_range(0.2, 1.8)
		var x_position: float = patch_center.x + cos(patch_angle) * patch_radius
		var z_position: float = patch_center.y + sin(patch_angle) * patch_radius
		var flower_scale: float = rng.randf_range(0.88, 1.25)
		flower.position = Vector3(x_position, 0.0, z_position)
		flower.rotation.y = rng.randf_range(0.0, TAU)
		flower.scale = Vector3.ONE * flower_scale
		add_child(flower)

		var stem_height: float = rng.randf_range(0.42, 0.65)
		var stem: MeshInstance3D = MeshInstance3D.new()
		var stem_mesh: CylinderMesh = CylinderMesh.new()
		stem_mesh.top_radius = 0.018
		stem_mesh.bottom_radius = 0.03
		stem_mesh.height = stem_height
		stem_mesh.radial_segments = 7
		stem.mesh = stem_mesh
		stem.position.y = stem_height * 0.5
		stem.material_override = stem_material
		flower.add_child(stem)

		for leaf_index: int in range(2):
			var leaf: MeshInstance3D = MeshInstance3D.new()
			leaf.mesh = leaf_mesh
			leaf.material_override = leaf_material
			leaf.scale = Vector3(1.25, 0.42, 0.62)
			if leaf_index == 0:
				leaf.position = Vector3(0.04, stem_height * 0.34, 0.0)
				leaf.rotation_degrees.z = -42.0
			else:
				leaf.position = Vector3(-0.04, stem_height * 0.58, 0.0)
				leaf.rotation_degrees.z = 42.0
			flower.add_child(leaf)

		var flower_color: Color = flower_colors[
			rng.randi_range(0, flower_colors.size() - 1)
		]
		var petal_material: StandardMaterial3D = StandardMaterial3D.new()
		petal_material.albedo_color = flower_color
		petal_material.roughness = 0.85

		var petal_count: int = 7
		var flower_head_y: float = stem_height + 0.035
		for petal_index: int in range(petal_count):
			var petal: MeshInstance3D = MeshInstance3D.new()
			var petal_angle: float = float(petal_index) / float(petal_count) * TAU
			petal.mesh = petal_mesh
			petal.material_override = petal_material
			petal.position = Vector3(
				cos(petal_angle) * 0.105,
				flower_head_y,
				sin(petal_angle) * 0.105
			)
			petal.rotation.y = -petal_angle
			petal.scale = Vector3(1.18, 0.58, 0.72)
			flower.add_child(petal)

		var center: MeshInstance3D = MeshInstance3D.new()
		center.mesh = center_mesh
		center.material_override = center_material
		center.position.y = flower_head_y + 0.015
		flower.add_child(center)


func _process(delta):
	# Advance the clock
	time_of_day += delta * 24.0 / (day_length_minutes * 60.0)

	if time_of_day >= 24.0:
		time_of_day -= 24.0

	update_day_night()


# -------------------------
# ENVIRONMENT
# -------------------------

func create_environment():
	var world_env = WorldEnvironment.new()
	world_environment = Environment.new()

	world_environment.background_mode = Environment.BG_SKY

	sky_material = ProceduralSkyMaterial.new()

	var sky = Sky.new()
	sky.sky_material = sky_material

	world_environment.sky = sky

	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	world_environment.ambient_light_energy = 0.8

	world_environment.fog_enabled = true
	world_environment.fog_density = 0.008
	world_environment.fog_light_color = Color(0.65, 0.75, 0.65)

	world_env.environment = world_environment
	add_child(world_env)


# -------------------------
# DAY AND NIGHT CYCLE
# -------------------------

func update_day_night():
	check_wolves()

	# Calculate daylight amount
	var daylight = clamp(
		sin((time_of_day - 6.0) / 12.0 * PI),
		0.0,
		1.0
	)

	# Rotate the sun
	sun.rotation_degrees = Vector3(
		(time_of_day - 12.0) * 15.0 - 90.0,
		-30.0,
		0.0
	)

	# Sun brightness
	sun.light_energy = lerp(0.03, 1.2, daylight)

	# Sun color
	var day_color = Color(1.0, 0.95, 0.82)
	var night_color = Color(0.25, 0.32, 0.55)

	sun.light_color = night_color.lerp(day_color, daylight)

	# Sky colors
	var day_sky = Color(0.35, 0.65, 0.95)
	var night_sky = Color(0.015, 0.025, 0.08)

	var day_horizon = Color(0.75, 0.85, 0.95)
	var night_horizon = Color(0.04, 0.05, 0.12)

	sky_material.sky_top_color = night_sky.lerp(day_sky, daylight)
	sky_material.sky_horizon_color = night_horizon.lerp(day_horizon, daylight)

	# Ambient lighting
	world_environment.ambient_light_energy = lerp(
		0.15,
		0.8,
		daylight
	)

	# Fog colors
	world_environment.fog_light_color = night_horizon.lerp(
		Color(0.65, 0.75, 0.65),
		daylight
	)

	# Update clock
	if clock_label:
		var hour = int(time_of_day)
		var minute = int((time_of_day - hour) * 60.0)

		clock_label.text = "%02d:%02d" % [hour, minute]


# -------------------------
# CLOCK
# -------------------------

func create_clock():
	var hud = get_node_or_null("HUD")

	if hud:
		clock_label = Label.new()
		clock_label.name = "TimeLabel"
		clock_label.position = Vector2(20, 45)
		clock_label.add_theme_font_size_override("font_size", 24)
		hud.add_child(clock_label)


# -------------------------
# FOREST GENERATION
# -------------------------

func create_forest():

	if tree_scene == null:
		print("Assign tree_scene in Inspector!")
		return

	for i in range(100):

		var tree = tree_scene.instantiate()
		tree.set_meta("world_id", "tree_" + str(i))

		var x = rng.randf_range(-45, 45)
		var z = rng.randf_range(-45, 45)

		if Vector2(x, z).length() < 10:
			continue

		add_child(tree)

		tree.position = Vector3(x, 0, z)

		var scale_size = rng.randf_range(0.8, 1.5)

		tree.scale = Vector3.ONE * scale_size

		tree.rotation.y = rng.randf_range(0, TAU)

		tree.add_to_group("saved_world_object")

# -------------------------
# ROCK GENERATION
# -------------------------


func create_rocks():
	if stone_scene == null:
		print("Stone scene is missing! Assign stone.tscn in the Inspector.")
		return

	for i in range(45):
		var rock = stone_scene.instantiate()

		var x = rng.randf_range(-45, 45)
		var z = rng.randf_range(-45, 45)

		rock.position = Vector3(x, 0.0, z)

		var rock_scale = rng.randf_range(0.7, 1.8)
		rock.scale = Vector3(rock_scale, rock_scale, rock_scale)
		rock.add_to_group("saved_world_object")

		add_child(rock)



# -------------------------
# BUSH GENERATION
# -------------------------



func create_bushes() -> void:
	var bush_mesh: SphereMesh = SphereMesh.new()
	bush_mesh.radius = 0.5
	bush_mesh.height = 0.9
	bush_mesh.radial_segments = 9
	bush_mesh.rings = 6

	var bush_colors: Array[Color] = [
		Color(0.12, 0.38, 0.07, 1.0),
		Color(0.17, 0.45, 0.08, 1.0),
		Color(0.22, 0.51, 0.11, 1.0),
		Color(0.08, 0.3, 0.055, 1.0)
	]
	var bush_materials: Array[StandardMaterial3D] = []
	for bush_color: Color in bush_colors:
		var bush_material: StandardMaterial3D = StandardMaterial3D.new()
		bush_material.albedo_color = bush_color
		bush_material.roughness = 1.0
		bush_materials.append(bush_material)

	var cluster_positions: Array[Vector3] = [
		Vector3(0.0, 0.42, 0.0),
		Vector3(-0.3, 0.39, 0.0),
		Vector3(0.3, 0.39, 0.0),
		Vector3(0.0, 0.38, 0.3),
		Vector3(0.0, 0.38, -0.3),
		Vector3(0.0, 0.7, 0.0)
	]
	var cluster_scales: Array[Vector3] = [
		Vector3(1.15, 0.9, 1.1),
		Vector3(0.9, 0.74, 0.82),
		Vector3(0.9, 0.74, 0.82),
		Vector3(0.82, 0.7, 0.9),
		Vector3(0.82, 0.7, 0.9),
		Vector3(0.78, 0.82, 0.78)
	]

	for bush_index: int in range(70):
		var bush: Node3D = Node3D.new()
		bush.add_to_group("saved_world_object")
		bush.name = "Bush_%03d" % bush_index
		var x_position: float = rng.randf_range(-45.0, 45.0)
		var z_position: float = rng.randf_range(-45.0, 45.0)
		bush.position = Vector3(x_position, 0.0, z_position)
		bush.rotation.y = rng.randf_range(0.0, TAU)
		bush.scale = Vector3(
			rng.randf_range(0.85, 1.25),
			rng.randf_range(0.8, 1.1),
			rng.randf_range(0.85, 1.25)
		)

		var palette_offset: int = rng.randi_range(0, bush_materials.size() - 1)
		for cluster_index: int in range(cluster_positions.size()):
			var leaf_cluster: MeshInstance3D = MeshInstance3D.new()
			leaf_cluster.mesh = bush_mesh
			leaf_cluster.position = cluster_positions[cluster_index]
			leaf_cluster.scale = cluster_scales[cluster_index]
			var material_index: int = (
				cluster_index + palette_offset
			) % bush_materials.size()
			leaf_cluster.material_override = bush_materials[material_index]
			bush.add_child(leaf_cluster)

		add_child(bush)


func check_wolves():

	var night = time_of_day >= 20.0 or time_of_day < 6.0

	# Spawn wolves when night begins
	if night and not wolves_active:
		spawn_wolves()
		wolves_active = true

	# Remove wolves when morning arrives
	elif not night and wolves_active:
		remove_wolves()
		wolves_active = false


func spawn_wolves():

	if wolf_scene == null:
		print("Wolf scene is missing!")
		return

	var player = get_tree().get_first_node_in_group("player")

	if player == null:
		print("Player not found!")
		return

	for i in range(wolves_at_night):

		var wolf = wolf_scene.instantiate()

		add_child(wolf)

		# Spawn wolves around the player
		var angle = randf_range(0, TAU)
		var distance = randf_range(12, 20)

		var spawn_position = player.global_position + Vector3(
			cos(angle) * distance,
			0,
			sin(angle) * distance
		)

		wolf.global_position = spawn_position

		spawned_wolves.append(wolf)

	print("WOLVES HAVE APPEARED!")


func remove_wolves():

	for wolf in spawned_wolves:
		if is_instance_valid(wolf):
			wolf.queue_free()

	spawned_wolves.clear()

	print("The wolves have disappeared!")

func rebuild_world(saved_seed: int):
	# Remove old generated objects
	for object in get_tree().get_nodes_in_group("saved_world_object"):
		object.free()

	# Restore the random seed
	world_seed = saved_seed
	rng.seed = world_seed

	# Generate the world again
	create_forest()
	create_rocks()
	create_bushes()
	create_grass()
	create_flowers()

	# Remove objects that were destroyed before saving
	for object in get_tree().get_nodes_in_group("saved_world_object"):
		var object_id = str(object.get_meta("world_id", ""))

		if destroyed_world_objects.has(object_id):
			object.free()

	print("WORLD REBUILT!")

func mark_object_destroyed(object_id: String):
	if not destroyed_world_objects.has(object_id):
		destroyed_world_objects.append(object_id)
