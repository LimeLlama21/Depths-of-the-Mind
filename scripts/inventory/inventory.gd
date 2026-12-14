extends Node
class_name Inventory

## Fixed-size inventory container.
## Holds slot data only; item add/remove systems are intentionally not implemented yet.

@export var slot_count: int = 8

## Each entry has the shape: { "item": ItemData, "quantity": int }
var slots: Array[Dictionary] = []


func _ready() -> void:
	_initialize_slots()


func _initialize_slots() -> void:
	slots.clear()
	for i in slot_count:
		slots.append({
			"item": null,
			"quantity": 0,
		})
