extends Node2D

## Base level script. Inherited by specific levels to provide spawn point lookup
## and runtime placement via LevelManager.

@export var spawn_point_path: NodePath = ^"SpawnPoint"


func _ready() -> void:
	LevelManager.place_player_at_spawn(self)


func get_spawn_point() -> Node2D:
	if not spawn_point_path.is_empty():
		var node := get_node_or_null(spawn_point_path) as Node2D
		if node != null:
			return node

	return get_tree().get_first_node_in_group(&"spawn_point") as Node2D
