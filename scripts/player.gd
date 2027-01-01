
extends CharacterBody3D

# Movement settings
@export var speed = 5.0
@export var jump_force = 4.5
@export var max_health: float = 100.0
@export var health: float = 100.0
var hunger: float = 100.0
var hunger_timer: float = 0.0
var mouse_sensitivity = 0.002

func _ready():
	mouse_sensitivity = SaveManager.mouse_sensitivity
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# References
@onready var head = $Head
@onready var camera = $Head/Camera3D

var gravity = 9.8

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_y(-event.relative.x * mouse_sensitivity)
			head.rotate_x(-event.relative.y * mouse_sensitivity)
			head.rotation.x = clamp(
				head.rotation.x,
				deg_to_rad(-85),
				deg_to_rad(85)
			)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton:
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta):

	# Hunger system
	hunger_timer += delta

	if hunger_timer >= 5.0:
		hunger_timer -= 5.0
		hunger = max(hunger - 1.0, 0.0)

		var hud = get_tree().get_first_node_in_group("hud")
		if hud:
			hud.update_hunger_bar()

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force

	# Movement input
	var input_dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
        "move_back"
	)

	# Move relative to where the player looks
	var direction = (
		transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	).normalized()

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()


# Chopping and collecting

@onready var ray = $Head/Camera3D/RayCast3D

func _input(event):
	# CHOP TREES WITH LEFT CLICK
	if event.is_action_pressed("chop") and not event.is_echo():
		ray.force_raycast_update()

		if ray.is_colliding():
			var target = ray.get_collider()

			if target.has_method("take_damage"):
				target.take_damage(1)
				print("TREE CHOPPED!")

	# COLLECT STONES WITH E
	if event.is_action_pressed("interact") and not event.is_echo():
		ray.force_raycast_update()

		if ray.is_colliding():
			var target = ray.get_collider()

			if target.has_method("collect"):
				target.collect()
				print("STONE COLLECTED!")


func take_damage(amount: float):
	health -= amount
	health = clamp(health, 0.0, max_health)

	var hud = get_tree().get_first_node_in_group("hud")

	if hud:
		hud.update_health_bar()

	print("Player health: ", health)

	if health <= 0:
		die()


func die():
	print("YOU DIED!")
