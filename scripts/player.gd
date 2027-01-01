class_name Player
extends Node2D
## Karelerde yürür, baktığı karedeki bıçağı ya da blok öbeğini alır ve bırakır, bıçakla keser.

signal cut_made

const STEP_TIME := 0.185
const SLASH_TIME := 0.3
const MOVES := {
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
}
const ANIM := {
	Vector2i.UP: "up", Vector2i.DOWN: "down", Vector2i.LEFT: "side", Vector2i.RIGHT: "side",
}
## Bıçak, bakılan yöne göre karşıdaki karenin bu kenarını keser (jam sürümündeki kural).
const SLASH_SIDE := {
	Vector2i.RIGHT: Vector2i.DOWN,
	Vector2i.DOWN: Vector2i.LEFT,
	Vector2i.LEFT: Vector2i.DOWN,
	Vector2i.UP: Vector2i.RIGHT,
}
const OK_TINT := Color(1, 1, 1, 0.75)
const BLOCKED_TINT := Color(1, 0.35, 0.35, 0.75)

var wave: Wave
var knife: Node2D
var active := false
var cell := Vector2i(3, 3)
var facing := Vector2i.DOWN
var knife_cell := Vector2i(5, 2)
var has_knife := false
var held: Array[Block] = []
var held_offsets: Array[Vector2i] = []
var _busy := 0.0
var _queued := ""  ## yürürken basılan tuş kaybolmasın diye bekletilir

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func start(new_wave: Wave, knife_node: Node2D, at: Vector2i, knife_at: Vector2i) -> void:
	wave = new_wave
	knife = knife_node
	cell = at
	knife_cell = knife_at
	facing = Vector2i.DOWN
	has_knife = false
	held.clear()
	held_offsets.clear()
	_busy = 0.0
	_queued = ""
	position = Wave.to_pos(cell)
	_idle()
	_follow()


func _process(delta: float) -> void:
	if wave == null:
		return
	_busy -= delta
	position = position.move_toward(Wave.to_pos(cell), Wave.CELL_SIZE / STEP_TIME * delta)
	if active and _busy <= 0.0:
		_read_input()
	_follow()


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	for action in ["grab", "slash_action"]:
		if event.is_action_pressed(action):
			_queued = action


func _read_input() -> void:
	var action_now := _queued
	_queued = ""
	if action_now == "grab":
		grab_release()
	elif action_now == "slash_action":
		slash()
	else:
		for action: String in MOVES:
			if Input.is_action_pressed(action):
				step(MOVES[action])
				return
		_idle()


## Bir kare yürür. Harita kenarındaysa yalnızca o yöne döner.
func step(dir: Vector2i) -> bool:
	facing = dir
	sprite.flip_h = dir == Vector2i.LEFT
	if not Wave.GRID.has_point(cell + dir):
		_idle()
		return false
	cell += dir
	_busy = STEP_TIME
	sprite.play("anim_" + ANIM[dir])
	return true


func grab_release() -> void:
	if has_knife:
		has_knife = false
		knife_cell = cell + facing if Wave.GRID.has_point(cell + facing) else cell
	elif not held.is_empty():
		if can_drop():
			var dropped := held
			var cells := _held_cells()
			held = []
			held_offsets = []
			for block in dropped:
				block.modulate = Color.WHITE
				block.z_index = 0
			wave.place(dropped, cells)
	elif knife_cell == cell + facing or knife_cell == cell:
		has_knife = true
	else:
		held = wave.cluster_at(cell + facing)
		for block in held:
			held_offsets.append(block.cell - cell)
			block.z_index = 2
		wave.lift(held)


func slash() -> bool:
	if not has_knife:
		return false
	_busy = SLASH_TIME
	sprite.play("atk_" + ANIM[facing])
	if not wave.cut(cell + facing, SLASH_SIDE[facing]):
		return false
	cut_made.emit()
	return true


func can_drop() -> bool:
	return wave.can_place(_held_cells())


func _held_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for offset in held_offsets:
		cells.append(cell + offset)
	return cells


func _idle() -> void:
	sprite.play("anim_" + ANIM[facing])
	sprite.stop()


## Taşınanları ve kesilecek kenar işaretini karakterin ekrandaki yerine göre günceller.
func _follow() -> void:
	if has_knife:
		knife.position = position + Vector2(34, 20)
		knife.scale = Vector2(1.2, 1.2)
	else:
		knife.position = Wave.to_pos(knife_cell)
		knife.scale = Vector2(2, 2)
	if not held.is_empty():
		var tint := OK_TINT if can_drop() else BLOCKED_TINT
		for i in held.size():
			held[i].position = position + Vector2(held_offsets[i]) * Wave.CELL_SIZE
			held[i].modulate = tint
	queue_redraw()


func _draw() -> void:
	if wave == null or not has_knife:
		return
	var side: Vector2i = SLASH_SIDE[facing]
	if not wave.is_joined(cell + facing, side):
		return
	var half := Wave.CELL_SIZE / 2.0
	var middle := Wave.to_pos(cell + facing) - position + Vector2(side) * half
	var along := Vector2(side.y, side.x) * half
	draw_line(middle - along, middle + along, Color(0.9, 0.1, 0.1), 8.0)
