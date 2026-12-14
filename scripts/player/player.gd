extends CharacterBody2D
class_name Player

## Basic 8-directional top-down movement (WASD), universal interaction (E), and occupancy controller.

@export var move_speed: float = 90.0
@export var acceleration: float = 1200.0
@export var friction: float = 1000.0

const InventoryScript := preload("res://scripts/inventory/inventory.gd")

const ACTION_BINDINGS := {
	&"move_left": KEY_A,
	&"move_right": KEY_D,
	&"move_up": KEY_W,
	&"move_down": KEY_S,
	&"interact": KEY_E,
}

@onready var inventory: InventoryScript = $Inventory
@onready var occupant: Occupant = $Occupant
@onready var interact_detector: Area2D = $InteractDetector


func _ready() -> void:
	add_to_group(&"player")
	_ensure_input_actions()


func _ensure_input_actions() -> void:
	for action_name: StringName in ACTION_BINDINGS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)

		var keycode: Key = ACTION_BINDINGS[action_name]
		var already_bound := false
		for event in InputMap.action_get_events(action_name):
			if event is InputEventKey and (event.physical_keycode == keycode or event.keycode == keycode):
				already_bound = true
				break

		if not already_bound:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode
			InputMap.action_add_event(action_name, key_event)


func _physics_process(delta: float) -> void:
	if occupant != null and occupant.is_movement_locked():
		velocity = Vector2.ZERO
		return

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if input_dir != Vector2.ZERO:
		velocity = velocity.move_toward(input_dir * move_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if _try_interact():
			get_viewport().set_input_as_handled()


func _try_interact() -> bool:
	if interact_detector == null:
		return false

	var best_target: Interactable = null
	var best_score: float = -INF

	for area in interact_detector.get_overlapping_areas():
		if area is Interactable and area.enabled:
			var dist := global_position.distance_to(area.global_position)
			var score := float(area.interact_priority) * 10000.0 - dist
			if score > best_score:
				best_score = score
				best_target = area

	if best_target == null:
		return false

	best_target.interact(self)
	return true
