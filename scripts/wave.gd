class_name Wave
extends Node2D
## Bir bulmaca: hedef kareler ve bloklar. Bütün kurallar kare (hücre) üzerinden işler, fizik kullanılmaz.

signal solved

const CELL_SIZE := 108
const GRID := Rect2i(0, 0, 17, 9)
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var targets := {}  ## hücre -> PuzzleCell
var blocks := {}  ## hücre -> Block; taşınan bloklar burada yer almaz
var is_solved := false


static func to_cell(pos: Vector2) -> Vector2i:
	return Vector2i((pos / CELL_SIZE).floor())


static func to_pos(at: Vector2i) -> Vector2:
	return (Vector2(at) + Vector2(0.5, 0.5)) * CELL_SIZE


func _ready() -> void:
	for target: PuzzleCell in $Targets.get_children():
		target.cell = to_cell(target.position)
		targets[target.cell] = target
	for block: Block in $Blocks.get_children():
		block.cell = to_cell(block.position)
		blocks[block.cell] = block
	refresh()


## İki komşu hücre birbirine bağlı mı: ikisinde de blok var ve aradaki kenar kesilmemiş.
func is_joined(at: Vector2i, side: Vector2i) -> bool:
	if not (blocks.has(at) and blocks.has(at + side)):
		return false
	return not blocks[at].cut_sides.has(side) and not blocks[at + side].cut_sides.has(-side)


func cluster_at(start: Vector2i) -> Array[Block]:
	var found: Array[Block] = []
	if not blocks.has(start):
		return found
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_back()
		found.append(blocks[at])
		for side in SIDES:
			if is_joined(at, side) and not seen.has(at + side):
				seen[at + side] = true
				queue.append(at + side)
	return found


func cut(at: Vector2i, side: Vector2i) -> bool:
	if not is_joined(at, side):
		return false
	blocks[at].cut_sides[side] = true
	blocks[at + side].cut_sides[-side] = true
	refresh()
	return true


func lift(cluster: Array[Block]) -> void:
	for block in cluster:
		blocks.erase(block.cell)
	refresh()


func can_place(cells: Array[Vector2i]) -> bool:
	for at in cells:
		if not GRID.has_point(at) or blocks.has(at):
			return false
	return true


func place(cluster: Array[Block], cells: Array[Vector2i]) -> void:
	for i in cluster.size():
		cluster[i].cell = cells[i]
		cluster[i].position = to_pos(cells[i])
		blocks[cells[i]] = cluster[i]
	refresh()
	if not is_solved and _check_solved():
		is_solved = true
		solved.emit()


func refresh() -> void:
	for target: PuzzleCell in targets.values():
		target.is_filled = blocks.has(target.cell)
	for at: Vector2i in blocks:
		blocks[at].set_border(SIDES.filter(func(side): return is_joined(at, side)))


## Her hedef kare dolu olmalı ve içerideki parçalar dışarı taşmamalı; fazlalık kesilmeli.
func _check_solved() -> bool:
	for at: Vector2i in targets:
		if not blocks.has(at):
			return false
		for side in SIDES:
			if is_joined(at, side) and not targets.has(at + side):
				return false
	return true
