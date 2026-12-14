extends CharacterBody3D


const SPEED = 50.0
const JUMP_VELOCITY = 100.0
const GRAVITY_MULT := 9.0
const MOUSE_SENSITIVITY := 0.003
const TURN_SPEED := 20.0

@export var idle_anim: String = "idle"
@export var walk_anim: String = "walk"
@export var jump_anim: String = "jumping"

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var model: Node3D = $Untitled 
@onready var anim_player: $Untitled/AnimationPlayer

func _ready() -> void:
	Intut.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera.rotation.x = clamp(
			camera.rotation.x - event.relative.y * MOUSE_SENSITIVITY,
			deg_to_rad(-65),
			deg_to_raf(45)
		)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * GRAVITY_MULT * delta * 3
		
	if input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
var input_dir := Input.get_vector("ui left","ui_right","ui_up","ui_down")
var cam_basis := camera_pivot.global_transform.basis
var forvard := -cam_basis.z
var right := -cam_basis.x
forward.y = 0.0
right.y = 0.0
forward = forward.normalized()
right = right.normalized(
	
var direction := (right * input_dir.x + forward * input_dir.y).normalized()

if direction != Vector3.ZERO:
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	
	var target_angle := atan2(direction.x,direction.z)
	model.rotation.y = lerp_angle(model.rotation.y, target_angle, TURN_SPEED * delta)
else:
	velocity.x = move_toward(velocity.x, 0, SPEED)
	velocity.x = move_toward(velocity.z, 0, SPEED)
	
move_and_slide()

if not is_on_flor():
	_play_anim(jump_anim)
elif direction != Vector3.ZERO:
	_play.anim(walk_anim)
	
