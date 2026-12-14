extends "res://scripts/rooms/level.gd"

## Tutorial level "Why?": player starts inside the bed, opens the placeholder
## "ADD PUZZLE" menu to get out of bed, then walks out of the room.

@onready var player: Player = $Player
@onready var bed: Bed = $Bed
@onready var game_camera: GameCamera = $GameCamera
@onready var add_puzzle_menu: AddPuzzleMenu = $AddPuzzleMenu
@onready var room_exit: RoomExit = $RoomExit

var _pending_exit_actor: Node = null


func _ready() -> void:
	super._ready()
	bed.exit_puzzle_requested.connect(_on_bed_exit_puzzle_requested)
	add_puzzle_menu.confirmed.connect(_on_puzzle_menu_confirmed)
	room_exit.exited.connect(_on_room_exited)

	if player.occupant != null and bed.occupiable != null:
		player.occupant.enter(bed.occupiable, Occupiable.Mode.INSIDE)
		if game_camera != null:
			game_camera.global_position = player.global_position


func _on_bed_exit_puzzle_requested(actor: Node) -> void:
	_pending_exit_actor = actor
	add_puzzle_menu.open()


func _on_puzzle_menu_confirmed() -> void:
	if _pending_exit_actor != null:
		bed.complete_exit_puzzle(_pending_exit_actor)
		_pending_exit_actor = null


func _on_room_exited(_body: Node2D) -> void:
	if LevelManager.current_level_index + 1 >= LevelManager.get_level_count():
		get_tree().call_deferred("reload_current_scene")
