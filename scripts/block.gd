class_name Block
extends Node2D
## Tek kare. Yan yana duran bloklar, aralarındaki kenar kesilmediyse birlikte taşınır.

## Kenar setindeki (assets/tiles) her görselin çizdiği kenarlar: 1 üst, 2 sağ, 4 alt, 8 sol.
const TILE_BY_BORDER := {
	15: 1, 13: 2, 7: 3, 5: 4, 4: 5, 1: 6, 14: 7, 11: 8,
	10: 9, 3: 10, 6: 11, 12: 12, 9: 13, 8: 14, 2: 15, 0: 16,
}
const SIDE_BIT := {
	Vector2i.UP: 1, Vector2i.RIGHT: 2, Vector2i.DOWN: 4, Vector2i.LEFT: 8,
}

var cell: Vector2i
var cut_sides := {}


func set_border(joined_sides: Array) -> void:
	var border := 15
	for side in joined_sides:
		border &= ~SIDE_BIT[side]
	$Border.texture = load("res://assets/tiles/%d.png" % TILE_BY_BORDER[border])
