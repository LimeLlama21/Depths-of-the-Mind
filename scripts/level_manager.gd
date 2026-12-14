extends Node

## Manages level names, ordering, and transitions between rooms.

signal level_changed(level_index: int, level_name: String)

## Ordered list of levels. Add new rooms here in progression order.
var levels: Array[Dictionary] = [
	{
		"name": "Why?",
		"scene_path": "res://scenes/rooms/why.tscn",
	},
]

var current_level_index: int = 0


func get_level_count() -> int:
	return levels.size()


func get_current_level_name() -> String:
	if current_level_index < 0 or current_level_index >= levels.size():
		return ""
	return levels[current_level_index]["name"]


func get_level_index_by_name(level_name: String) -> int:
	for i in levels.size():
		if levels[i]["name"] == level_name:
			return i
	return -1


func load_level(index: int) -> void:
	if index < 0 or index >= levels.size():
		push_warning("LevelManager: Invalid level index %d." % index)
		return

	current_level_index = index
	var level_data: Dictionary = levels[index]
	get_tree().change_scene_to_file(level_data["scene_path"])
	level_changed.emit(current_level_index, level_data["name"])


func load_level_by_name(level_name: String) -> void:
	var index := get_level_index_by_name(level_name)
	if index == -1:
		push_warning("LevelManager: Level '%s' not found." % level_name)
		return
	load_level(index)


func load_next_level() -> bool:
	var next_index := current_level_index + 1
	if next_index >= levels.size():
		return false
	load_level(next_index)
	return true


func place_player_at_spawn(level_root: Node = null) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null and level_root != null:
		player = level_root.get_node_or_null("Player") as Node2D
	if player == null:
		return

	var spawn: Node2D = null
	if level_root != null and level_root.has_method("get_spawn_point"):
		spawn = level_root.call("get_spawn_point") as Node2D
	if spawn == null:
		spawn = get_tree().get_first_node_in_group(&"spawn_point") as Node2D

	if spawn != null:
		player.global_position = spawn.global_position
