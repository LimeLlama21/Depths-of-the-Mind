extends Node2D
class_name Occupiable

## Allows an Occupant to be INSIDE or ON this object when it has the matching tag.

enum Mode {
	NONE,
	INSIDE,
	ON,
}

const TAG_INSIDE: StringName = &"inside"
const TAG_ON: StringName = &"on"

signal occupant_entered(occupant: Node, mode: Mode)
signal occupant_exited(occupant: Node, previous_mode: Mode)

## Tags controlling whether an occupant can be "inside" or "on" this object.
@export var tags: Array[StringName] = []
@export var locks_movement: bool = true

@export_group("Anchors")
@export var inside_anchor: Node2D
@export var on_anchor: Node2D
@export var exit_anchor: Node2D
@export var inside_offset: Vector2 = Vector2.ZERO
@export var on_offset: Vector2 = Vector2(0, -4)
@export var exit_offset: Vector2 = Vector2(0, 24)

@export_group("Visual Layering")
@export var inside_z_index: int = 0
@export var on_z_index: int = 2

var current_occupant: Node = null
var current_mode: Mode = Mode.NONE


func _ready() -> void:
	for tag in tags:
		if not is_in_group(tag):
			add_to_group(tag)


func has_tag(tag: StringName) -> bool:
	return (tag in tags) or is_in_group(tag)


func add_tag(tag: StringName) -> void:
	if tag not in tags:
		tags.append(tag)
	if not is_in_group(tag):
		add_to_group(tag)


func remove_tag(tag: StringName) -> void:
	tags.erase(tag)
	if is_in_group(tag):
		remove_from_group(tag)


func can_accept_mode(mode: Mode) -> bool:
	match mode:
		Mode.INSIDE:
			return has_tag(TAG_INSIDE)
		Mode.ON:
			return has_tag(TAG_ON)
		_:
			return false


func get_supported_modes() -> Array[Mode]:
	var modes: Array[Mode] = []
	if can_accept_mode(Mode.INSIDE):
		modes.append(Mode.INSIDE)
	if can_accept_mode(Mode.ON):
		modes.append(Mode.ON)
	return modes


func is_occupied() -> bool:
	return current_occupant != null


func get_anchor_global_position(mode: Mode) -> Vector2:
	match mode:
		Mode.INSIDE:
			return inside_anchor.global_position if inside_anchor != null else global_position + inside_offset
		Mode.ON:
			return on_anchor.global_position if on_anchor != null else global_position + on_offset
		_:
			return global_position


func get_exit_global_position() -> Vector2:
	return exit_anchor.global_position if exit_anchor != null else global_position + exit_offset
