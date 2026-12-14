extends Resource
class_name ItemData

## Base resource definition for an inventory item.

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var max_stack: int = 1
