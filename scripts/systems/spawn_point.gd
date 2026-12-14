extends Marker2D
class_name SpawnPoint

## Universal level spawn point. Place one in any level to define where the player spawns.

const GROUP_NAME: StringName = &"spawn_point"

@export var spawn_id: StringName = &"default"


func _ready() -> void:
	if not is_in_group(GROUP_NAME):
		add_to_group(GROUP_NAME)


static func find_in_tree(tree: SceneTree, id: StringName = &"default") -> SpawnPoint:
	if tree == null:
		return null

	var nodes := tree.get_nodes_in_group(GROUP_NAME)
	var fallback: SpawnPoint = null

	for node in nodes:
		if node is SpawnPoint:
			if node.spawn_id == id:
				return node
			if fallback == null:
				fallback = node

	return fallback
