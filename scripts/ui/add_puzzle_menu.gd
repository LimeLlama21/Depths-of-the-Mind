extends CanvasLayer
class_name AddPuzzleMenu

## Placeholder puzzle menu for getting out of bed.

signal confirmed

@onready var panel: PanelContainer = $CenterContainer/PanelContainer
@onready var confirm_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ConfirmButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	panel.visible = false
	confirm_button.pressed.connect(_on_confirm_pressed)


func open() -> void:
	panel.visible = true
	GameManager.set_state(GameManager.GameState.PAUSED)
	confirm_button.grab_focus()


func close() -> void:
	panel.visible = false
	GameManager.set_state(GameManager.GameState.PLAYING)


func _on_confirm_pressed() -> void:
	close()
	confirmed.emit()
