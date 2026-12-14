extends Node
class_name Occupant

## Component allowing its parent Node2D/CharacterBody2D to enter (INSIDE) or mount (ON)
## any Occupiable that carries the corresponding tag.

signal entered(occupiable: Occupiable, mode: Occupiable.Mode)
signal exited(occupiable: Occupiable, previous_mode: Occupiable.Mode)

var current_occupiable: Occupiable = null
var current_mode: Occupiable.Mode = Occupiable.Mode.NONE

var _saved_z_index: int = 0
var _saved_collision_layer: int = 0
var _saved_collision_mask: int = 0


func _get_body() -> Node2D:
	return get_parent() as Node2D


func is_occupying() -> bool:
	return current_occupiable != null


func is_inside() -> bool:
	return current_mode == Occupiable.Mode.INSIDE


func is_on() -> bool:
	return current_mode == Occupiable.Mode.ON


func is_movement_locked() -> bool:
	return current_occupiable != null and current_occupiable.locks_movement


func can_enter(target: Occupiable, mode: Occupiable.Mode) -> bool:
	if target == null or is_occupying() or target.is_occupied():
		return false
	return target.can_accept_mode(mode)


func enter(target: Occupiable, mode: Occupiable.Mode) -> bool:
	if not can_enter(target, mode):
		return false

	var body := _get_body()
	if body == null:
		return false

	_saved_z_index = body.z_index
	if body is CollisionObject2D:
		var col := body as CollisionObject2D
		_saved_collision_layer = col.collision_layer
		_saved_collision_mask = col.collision_mask
		col.collision_layer = 0
		col.collision_mask = 0

	if body is CharacterBody2D:
		(body as CharacterBody2D).velocity = Vector2.ZERO

	current_occupiable = target
	current_mode = mode
	target.current_occupant = self
	target.current_mode = mode

	body.global_position = target.get_anchor_global_position(mode)
	body.z_index = target.inside_z_index if mode == Occupiable.Mode.INSIDE else target.on_z_index

	entered.emit(target, mode)
	target.occupant_entered.emit(self, mode)
	return true


func exit() -> bool:
	if not is_occupying():
		return false

	var body := _get_body()
	var prev_target := current_occupiable
	var prev_mode := current_mode

	if body != null:
		body.z_index = _saved_z_index
		if body is CollisionObject2D:
			var col := body as CollisionObject2D
			col.collision_layer = _saved_collision_layer
			col.collision_mask = _saved_collision_mask
		if body is CharacterBody2D:
			(body as CharacterBody2D).velocity = Vector2.ZERO
		body.global_position = prev_target.get_exit_global_position()

	prev_target.current_occupant = null
	prev_target.current_mode = Occupiable.Mode.NONE
	current_occupiable = null
	current_mode = Occupiable.Mode.NONE

	exited.emit(prev_target, prev_mode)
	prev_target.occupant_exited.emit(self, prev_mode)
	return true
