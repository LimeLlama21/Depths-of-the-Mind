extends StaticBody2D
class_name Bed

## Generic-block bed with an Occupiable ("inside" tag) and Interactable.

signal exit_puzzle_requested(actor: Node)

@export var requires_puzzle_to_exit: bool = true

var puzzle_cleared: bool = false

@onready var occupiable: Occupiable = $Occupiable
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)


func _on_interacted(actor: Node) -> void:
	var occupant := actor.get_node_or_null("Occupant") as Occupant
	if occupant == null:
		return

	if occupant.current_occupiable == occupiable:
		if requires_puzzle_to_exit and not puzzle_cleared:
			exit_puzzle_requested.emit(actor)
		else:
			occupant.exit()
	elif not occupiable.is_occupied() and occupant.can_enter(occupiable, Occupiable.Mode.INSIDE):
		occupant.enter(occupiable, Occupiable.Mode.INSIDE)


func complete_exit_puzzle(actor: Node) -> void:
	puzzle_cleared = true
	var occupant := actor.get_node_or_null("Occupant") as Occupant
	if occupant != null and occupant.current_occupiable == occupiable:
		occupant.exit()
