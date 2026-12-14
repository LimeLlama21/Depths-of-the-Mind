extends Area2D
class_name Interactable

## Generic interaction zone. Emits `interacted` when triggered by an actor.

signal interacted(actor: Node)

@export var enabled: bool = true
@export var interact_priority: int = 0


func interact(actor: Node) -> void:
	if not enabled:
		return
	interacted.emit(actor)
