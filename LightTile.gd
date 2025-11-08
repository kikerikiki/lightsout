extends Button

signal tile_clicked(row: int, col: int)

@export var row: int = 0
@export var col: int = 0

var is_on: bool = true

func _ready() -> void:
	toggle_mode = false
	focus_mode = Control.FOCUS_NONE
	_update_visual()
	pressed.connect(_on_pressed)

func set_state(on: bool) -> void:
	is_on = on
	_update_visual()

func toggle() -> void:
	set_state(!is_on)

func _update_visual() -> void:
	self_modulate = Color(1.0, 0.95, 0.4) if is_on else Color(0.12, 0.12, 0.12)

	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _on_pressed() -> void:
	tile_clicked.emit(row, col)
