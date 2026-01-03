extends CharacterBody3D

# --- Settings ---
@export var speed : float = 5.0
@export var sprint_speed : float = 9.0
@export var jump_velocity : float = 4.5
@export var mouse_sensitivity : float = 0.003

# --- Nodes ---
# We use find_child to be safe, even if you rename things slightly
@onready var head = find_child("Head")
@onready var camera = find_child("Camera3D")

func _ready():
	# Capture the mouse so you can look around
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	# 1. Mouse Look Logic
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		# Stop the head from rotating too far up/down
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-90), deg_to_rad(90))

	# 2. Escape Key to show cursor
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Click to capture again
	if event is InputEventMouseButton and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	# Apply Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle Jump
	if is_on_floor() and (Input.is_action_just_pressed("jump") or Input.is_key_pressed(KEY_SPACE)):
		velocity.y = jump_velocity

	# --- FAILSAFE MOVEMENT LOGIC ---
	# This function (defined below) forces movement even if Input Map is broken
	var input_dir = get_robust_input()
	
	# Determine current speed (Sprint check)
	var current_speed = speed
	if Input.is_action_pressed("sprint") or Input.is_key_pressed(KEY_SHIFT):
		current_speed = sprint_speed

	# Move the player
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()

# --- THE MAGIC FIX ---
# This function checks your Input Map FIRST. 
# If it finds nothing (0,0), it manually checks the W/A/S/D keys.
func get_robust_input() -> Vector2:
	# 1. Try the Input Map
	var vector = Input.get_vector("left", "right", "forward", "backward")
	
	# 2. If Input Map worked, return it immediately
	if vector.length() > 0:
		return vector
	
	# 3. If Input Map failed (vector is zero), check RAW KEYS
	var x_axis = 0.0
	var y_axis = 0.0
	
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_W):
		y_axis -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_S):
		y_axis += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_A):
		x_axis -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_D):
		x_axis += 1.0
		
	return Vector2(x_axis, y_axis)
