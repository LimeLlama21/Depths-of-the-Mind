extends Area2D
class_name RoomExit

## Trigger zone for walking out of a room.

signal exited(body: Node2D)

var _triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _triggered:
		return
	if body is Player:
		_triggered = true
		exited.emit(body)
		LevelManager.call_deferred("load_next_level")
