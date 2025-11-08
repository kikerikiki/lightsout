extends Control

@export var grid_size: int = 5       
@export var tile_scene: PackedScene    

@onready var grid: GridContainer = $VBox/Grid
@onready var status_label: Label = $VBox/HBox/Status
@onready var btn_shuffle: Button = $VBox/HBox/Shuffle
@onready var btn_reset: Button = $VBox/HBox/Reset

var tiles: Array = []      
var start_pattern: Array

func _ready() -> void:
	grid.columns = grid_size
	_build_grid()
	_connect_ui()
	_reset_to_all_on()
	_shuffle_solvable(12)
	_update_status()

func _build_grid() -> void:
	tiles.clear()
	_clear_children(grid)
	for r in range(grid_size):
		var row_arr: Array = []
		for c in range(grid_size):
			var t = tile_scene.instantiate()
			t.custom_minimum_size = Vector2(64, 64)
			t.row = r
			t.col = c
			t.tile_clicked.connect(_on_tile_clicked)
			grid.add_child(t)
			row_arr.append(t)
		tiles.append(row_arr)

func _connect_ui() -> void:
	btn_shuffle.pressed.connect(func():
		_reset_to_all_on()
		_shuffle_solvable(12)
		_update_status()
	)
	btn_reset.pressed.connect(func():
		_apply_pattern(start_pattern)
		_update_status()
	)

func _on_tile_clicked(r: int, c: int) -> void:
	_toggle_at(r, c)
	_toggle_at(r - 1, c)
	_toggle_at(r + 1, c)
	_toggle_at(r, c - 1)
	_toggle_at(r, c + 1)
	_update_status()
	_check_win()

func _toggle_at(r: int, c: int) -> void:
	if r < 0 or r >= grid_size or c < 0 or c >= grid_size:
		return
	tiles[r][c].toggle()

func _reset_to_all_on() -> void:
	for r in range(grid_size):
		for c in range(grid_size):
			tiles[r][c].set_state(true)
	start_pattern = _capture_pattern()

func _capture_pattern() -> Array:
	var p: Array = []
	for r in range(grid_size):
		var row_bools: Array = []
		for c in range(grid_size):
			row_bools.append(tiles[r][c].is_on)
		p.append(row_bools)
	return p

func _apply_pattern(p: Array) -> void:
	for r in range(grid_size):
		for c in range(grid_size):
			tiles[r][c].set_state(p[r][c])

func _shuffle_solvable(steps: int = 10) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(steps):
		var rr = rng.randi_range(0, grid_size - 1)
		var cc = rng.randi_range(0, grid_size - 1)
		_on_tile_clicked(rr, cc)
	start_pattern = _capture_pattern()

func _check_win() -> void:
	for r in range(grid_size):
		for c in range(grid_size):
			if tiles[r][c].is_on:
				return
	status_label.text = "Geschafft! Alle Lichter sind aus."
	_set_input_enabled(false)

func _set_input_enabled(enabled: bool) -> void:
	for r in range(grid_size):
		for c in range(grid_size):
			tiles[r][c].disabled = not enabled

func _update_status() -> void:
	var on_count := 0
	for r in range(grid_size):
		for c in range(grid_size):
			if tiles[r][c].is_on:
				on_count += 1
	status_label.text = "Lichter an: %d" % on_count

func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
