# Surface-level overhead manager only: coordinates high-level game flow (state,
# scene transitions, global signals) without owning low-level system logic.
extends Node

enum GameState {
	PLAYING,
	PAUSED,
}

var current_state: GameState = GameState.PLAYING


func set_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	current_state = new_state
	get_tree().paused = (current_state == GameState.PAUSED)
