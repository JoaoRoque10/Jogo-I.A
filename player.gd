extends CharacterBody3D

@export var walk_speed: float = 3.2
@export var run_speed: float = 5.8
@export var acceleration: float = 24.0
@export var friction: float = 20.0
@export var attack_lunge_speed: float = 4.2
@export var sprite_node_path: NodePath = ^"Sprite3D"
@export var dust_node_path: NodePath = ^"FootDust"

# Exact direction mapping verified visually against Knight Walk/Idle sheets:
# Right(+X)=6, Down-Right=7, Down(+Z)=8, Down-Left=1, Left(-X)=2, Up-Left=3, Up(-Z)=4, Up-Right=5
const DIR_MAP: Array[int] = [6, 7, 8, 1, 2, 3, 4, 5]

const ANIM_DATA := {
	"Idle": {"hframes": 5, "vframes": 4, "frames": 17, "fps": 7.0, "loop": true, "step_frames": []},
	"Walk": {"hframes": 4, "vframes": 3, "frames": 11, "fps": 12.0, "loop": true, "step_frames": [2, 8]},
	"Run": {"hframes": 3, "vframes": 3, "frames": 8, "fps": 14.0, "loop": true, "step_frames": [1, 5]},
	"Attack": {"hframes": 4, "vframes": 4, "frames": 15, "fps": 15.0, "loop": false, "step_frames": []},
}

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _textures: Dictionary = {}
var _sprite: Sprite3D
var _dust: GPUParticles3D
var _current_anim: String = "Idle"
var _current_dir: int = 8  # dir8 = facing camera (down)
var _last_move_dir: Vector3 = Vector3(0.7071, 0.0, 0.7071)
var _frame_time: float = 0.0
var _frame_index: int = 0
var _is_attacking: bool = false
var _was_on_floor: bool = true
var _base_sprite_scale: Vector3 = Vector3.ONE
var _visual_scale: Vector3 = Vector3.ONE
var _bob_phase: float = 0.0


func _ready() -> void:
	_sprite = get_node_or_null(sprite_node_path) as Sprite3D
	_dust = get_node_or_null(dust_node_path) as GPUParticles3D
	if _sprite != null:
		_base_sprite_scale = _sprite.scale
	for anim_name in ANIM_DATA.keys():
		var dir_textures: Dictionary = {}
		for d in range(1, 9):
			var path := "res://assets/knight/%s/Knight_%s_dir%d.png" % [anim_name, anim_name, d]
			dir_textures[d] = load(path)
		_textures[anim_name] = dir_textures
	_apply_sprite_frame()


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	if not on_floor:
		velocity.y -= gravity * delta
	elif not _was_on_floor:
		# Soft landing squash
		_visual_scale = Vector3(1.14, 0.86, 1.0)
		_spawn_dust()
	_was_on_floor = on_floor

	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var running: bool = Input.is_key_pressed(KEY_SHIFT)
	var target_speed: float = run_speed if running else walk_speed

	if Input.is_action_just_pressed("ui_accept") and not _is_attacking:
		_is_attacking = true
		_set_anim("Attack")
		_visual_scale = Vector3(1.12, 0.9, 1.0)
		# Forward lunge in the direction the knight is facing
		velocity.x = _last_move_dir.x * attack_lunge_speed
		velocity.z = _last_move_dir.z * attack_lunge_speed
		_spawn_dust()

	if _is_attacking:
		# Quick decay of lunge impulse
		velocity.x = move_toward(velocity.x, 0.0, friction * 0.9 * delta)
		velocity.z = move_toward(velocity.z, 0.0, friction * 0.9 * delta)
	elif input_dir.length() > 0.0:
		var direction: Vector3 = Vector3(input_dir.x, 0.0, input_dir.y).rotated(Vector3.UP, deg_to_rad(45.0)).normalized()
		_last_move_dir = direction
		velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)

		_current_dir = _input_to_dir(input_dir)
		var next_anim := "Run" if running else "Walk"
		if _current_anim == "Idle":
			_visual_scale = Vector3(0.94, 1.06, 1.0)
		_set_anim(next_anim)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.z = move_toward(velocity.z, 0.0, friction * delta)
		if _current_anim != "Idle":
			_visual_scale = Vector3(1.06, 0.94, 1.0)
			_set_anim("Idle")

	move_and_slide()
	_update_animation(delta)
	_update_motion_feel(delta)


func _input_to_dir(input_dir: Vector2) -> int:
	var angle_deg: float = rad_to_deg(atan2(input_dir.y, input_dir.x))
	if angle_deg < 0.0:
		angle_deg += 360.0
	var sector: int = int(round(angle_deg / 45.0)) % 8
	return DIR_MAP[sector]


func _set_anim(anim_name: String) -> void:
	if _current_anim == anim_name:
		return
	_current_anim = anim_name
	_frame_index = 0
	_frame_time = 0.0
	_apply_sprite_frame()


func _update_animation(delta: float) -> void:
	var info: Dictionary = ANIM_DATA[_current_anim]
	var fps: float = info["fps"]
	var total_frames: int = info["frames"]
	var loop: bool = info["loop"]
	var step_frames: Array = info["step_frames"]

	# Slightly scale Walk/Run playback with actual horizontal speed so feet stay planted
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var speed_factor := 1.0
	if _current_anim == "Walk":
		speed_factor = clampf(horiz_speed / maxf(walk_speed, 0.01), 0.55, 1.2)
	elif _current_anim == "Run":
		speed_factor = clampf(horiz_speed / maxf(run_speed, 0.01), 0.7, 1.2)

	_frame_time += delta * speed_factor
	var frame_duration: float = 1.0 / fps
	while _frame_time >= frame_duration:
		_frame_time -= frame_duration
		_frame_index += 1
		if _frame_index >= total_frames:
			if loop:
				_frame_index = 0
			else:
				_is_attacking = false
				_current_anim = "Idle"
				_frame_index = 0
				_frame_time = 0.0
				break
		elif _frame_index in step_frames and is_on_floor():
			_spawn_dust()
			_visual_scale = Vector3(1.04, 0.96, 1.0)

	_apply_sprite_frame()


func _update_motion_feel(delta: float) -> void:
	if _sprite == null:
		return
	_visual_scale = _visual_scale.lerp(Vector3.ONE, 14.0 * delta)
	_sprite.scale = _base_sprite_scale * _visual_scale

	# Subtle rhythmic bounce aligned to movement so the knight feels grounded & weighty
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var target_y := -0.98
	if _current_anim == "Walk" and horiz_speed > 0.2:
		_bob_phase += delta * 12.0
		target_y += absf(sin(_bob_phase)) * 0.045
	elif _current_anim == "Run" and horiz_speed > 0.2:
		_bob_phase += delta * 15.0
		target_y += absf(sin(_bob_phase)) * 0.09
	else:
		_bob_phase = 0.0
	_sprite.position.y = lerpf(_sprite.position.y, target_y, 18.0 * delta)


func _spawn_dust() -> void:
	if _dust != null:
		_dust.restart()
		_dust.emitting = true


func _apply_sprite_frame() -> void:
	if _sprite == null:
		return
	var info: Dictionary = ANIM_DATA[_current_anim]
	_sprite.texture = _textures[_current_anim][_current_dir]
	_sprite.hframes = info["hframes"]
	_sprite.vframes = info["vframes"]
	_sprite.frame = _frame_index
