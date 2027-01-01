extends CanvasLayer
## Bulmaca geçişi: hayaletler ekranı kaplar, sahne arkada değişir, hayaletler çekilir.

const FADE_TIME := 0.9

@onready var cover: Control = $Cover


func _ready() -> void:
	cover.modulate.a = 0.0
	cover.hide()


func fade_in() -> void:
	cover.show()
	await _fade(1.0)


func fade_out() -> void:
	await _fade(0.0)
	cover.hide()


func _fade(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(cover, "modulate:a", alpha, FADE_TIME)
	await tween.finished
