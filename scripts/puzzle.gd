class_name PuzzleCell
extends Node2D
## Doldurulması gereken hedef kare.

const EMPTY_COLOR := Color(1.0, 0.52, 0.0, 0.35)
const FILLED_COLOR := Color(1.0, 0.52, 0.0, 0.85)

var cell: Vector2i
var is_filled := false:
	set(value):
		is_filled = value
		$Fill.color = FILLED_COLOR if value else EMPTY_COLOR
