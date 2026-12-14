extends CanvasLayer
class_name InventoryUI

## Minimal inventory UI displaying empty slots. Toggled with I or Tab.

const InventoryScript := preload("res://scripts/inventory/inventory.gd")

@export var inventory: InventoryScript
@export var slot_size: Vector2 = Vector2(20, 20)

@onready var panel: PanelContainer = $CenterContainer/PanelContainer
@onready var slot_grid: GridContainer = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SlotGrid


func _ready() -> void:
	panel.visible = false
	_rebuild_slots()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		panel.visible = not panel.visible
		get_viewport().set_input_as_handled()


func _rebuild_slots() -> void:
	for child in slot_grid.get_children():
		child.queue_free()

	var count: int = inventory.slot_count if inventory != null else 8
	for i in count:
		var slot_panel := Panel.new()
		slot_panel.custom_minimum_size = slot_size
		slot_grid.add_child(slot_panel)
