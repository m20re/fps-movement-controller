extends CharacterBody3D

@onready var head: Node3D = $Head
@onready var standing_collision: CollisionShape3D = $StandingCollision
@onready var crouching_collision: CollisionShape3D = $CrouchingCollision
@onready var ray_cast: RayCast3D = $RayCast3D

var crouching_camera_y:   float = 0.0
var standing_camera_y: float = 0.0

# Running vars
@export var current_speed:   float = 0.0 
@export var sprint_speed:    float = 7.0
@export var walking_speed:   float = 5.0
@export var crouching_speed: float = 3.0

var mouse_sens: float = 0.2

# Lerp Vars
const LERP_SPEED: float = 12.0 
var direction: Vector3 = Vector3.ZERO

const JUMP_VELOCITY = 4.5

func _ready() -> void:
	current_speed = walking_speed
	# "Capture" the mouse
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	# Heights for crouching/standing (assumes "center" is on floor)
	crouching_camera_y = crouching_collision.shape.height - .2
	standing_camera_y  = standing_collision.shape.height - .2

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y( deg_to_rad(-event.relative.x * mouse_sens) )
		head.rotate_x( deg_to_rad(-event.relative.y * mouse_sens) )
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _physics_process(delta: float) -> void:
	# Crouching
	if Input.is_action_pressed("crouch") and is_on_floor():
		# move the camera downward
		head.position.y = lerp(head.position.y, crouching_camera_y, delta * LERP_SPEED)
		current_speed = crouching_speed
		# toggle crouching collision
		standing_collision.disabled  = true
		crouching_collision.disabled = false
	# if there is an object above us, prevent from uncrouching
	elif ray_cast.is_colliding():
		print("Colliding!")
		# Mantains the crouching state
		head.position.y = crouching_camera_y
	else:
		standing_collision.disabled  = false
		crouching_collision.disabled = true
		# Sprint
		if Input.is_action_pressed("sprint") and is_on_floor():
			head.position.y = lerp(head.position.y, standing_camera_y, delta * LERP_SPEED)
			current_speed = sprint_speed
		else:
			head.position.y = lerp(head.position.y, standing_camera_y, delta * LERP_SPEED)
			current_speed = walking_speed
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * LERP_SPEED)
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
