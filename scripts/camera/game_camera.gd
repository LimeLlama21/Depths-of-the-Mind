extends Camera2D
class_name GameCamera

## Top-down camera with a state machine. Defaults to following the player.

enum State {
	FOLLOW,
	FIXED,
	PAN_TO,
	LOCKED,
}

signal state_changed(old_state: State, new_state: State)
signal pan_finished

@export var target: Node2D
@export var initial_state: State = State.FOLLOW
@export var follow_speed: float = 10.0
@export var smooth_follow: bool = true
@export var pan_speed: float = 120.0
@export var pan_arrival_threshold: float = 1.0

var current_state: State = State.FOLLOW
var fixed_position: Vector2 = Vector2.ZERO
var pan_target_position: Vector2 = Vector2.ZERO
var _active_pan_speed: float = 120.0


func _ready() -> void:
	if target == null:
		target = _find_default_player()

	current_state = initial_state
	_enter_state(current_state)

	if current_state == State.FOLLOW and target != null:
		global_position = target.global_position


func _physics_process(delta: float) -> void:
	match current_state:
		State.FOLLOW:
			_process_follow(delta)
		State.FIXED:
			global_position = fixed_position
		State.PAN_TO:
			_process_pan(delta)
		State.LOCKED:
			pass


func set_state(new_state: State) -> void:
	if current_state == new_state:
		return
	var old_state := current_state
	_exit_state(old_state)
	current_state = new_state
	_enter_state(new_state)
	state_changed.emit(old_state, new_state)


func follow_player(player_node: Node2D = null) -> void:
	if player_node != null:
		target = player_node
	elif target == null:
		target = _find_default_player()
	set_state(State.FOLLOW)


func fix_at(pos: Vector2) -> void:
	fixed_position = pos
	set_state(State.FIXED)


func pan_to(pos: Vector2, speed: float = -1.0) -> void:
	pan_target_position = pos
	_active_pan_speed = speed if speed > 0.0 else pan_speed
	set_state(State.PAN_TO)


func lock() -> void:
	set_state(State.LOCKED)


func _enter_state(state: State) -> void:
	match state:
		State.FOLLOW:
			if target == null:
				target = _find_default_player()
		State.FIXED:
			if fixed_position == Vector2.ZERO:
				fixed_position = global_position
		State.PAN_TO:
			if _active_pan_speed <= 0.0:
				_active_pan_speed = pan_speed
		State.LOCKED:
			pass


func _exit_state(_state: State) -> void:
	pass


func _process_follow(delta: float) -> void:
	if target == null:
		target = _find_default_player()
		if target == null:
			return

	if smooth_follow:
		global_position = global_position.lerp(target.global_position, 1.0 - exp(-follow_speed * delta))
	else:
		global_position = target.global_position


func _process_pan(delta: float) -> void:
	global_position = global_position.move_toward(pan_target_position, _active_pan_speed * delta)
	if global_position.distance_to(pan_target_position) <= pan_arrival_threshold:
		global_position = pan_target_position
		pan_finished.emit()
		set_state(State.LOCKED)


func _find_default_player() -> Node2D:
	var grouped := get_tree().get_first_node_in_group(&"player") as Node2D
	if grouped != null:
		return grouped
	if get_parent() != null:
		return get_parent().get_node_or_null("Player") as Node2D
	return null
