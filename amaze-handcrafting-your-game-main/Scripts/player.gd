extends CharacterBody3D

# Movement Properties
@export var SPEED = 3.0
@export var JUMP_VELOCITY = 4.5
@export var SENSITIVITY = 0.003

# Interaction Properties
@export var RAY_LENGTH = 10
@export var FLOOR : Node
@export var DIALOGUE_UI : Node

@onready var camera_3d: Camera3D = $Camera3D

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

# Handle mouse look and quit input
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * SENSITIVITY)
		camera_3d.rotate_x(-event.relative.y * SENSITIVITY)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-40), deg_to_rad(60))
	
	# Quit game when Esc is pressed
	if Input.is_action_just_pressed("esc"):
		get_tree().quit()
		
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
	
	# Handle left click to initiate interactions
	if Input.is_action_just_pressed("interact"):
		if DIALOGUE_UI.is_bubble_visible():
			DIALOGUE_UI.hide_bubble()
		else:
			attempt_interaction(get_viewport().get_mouse_position())
	

func attempt_interaction(mousepos):	
	var from = camera_3d.project_ray_origin(mousepos)
	var to = from + camera_3d.project_ray_normal(mousepos) * RAY_LENGTH
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.exclude = [self, FLOOR]

	var result = get_world_3d().direct_space_state.intersect_ray(query)
	if not result:
		return
	
	var hit = result.collider.get_parent().get_parent()
	if hit.has_method("get_title"):
		DIALOGUE_UI.show_bubble(hit.get_title(), hit.get_description())
		if hit.has_method("open_club"):
			hit.open_club()
