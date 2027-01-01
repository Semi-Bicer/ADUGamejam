extends Control
## Metni harf harf yazar. Yazı tipi Türkçe harf içermediği için metinler ASCII.

const CHARS_PER_SECOND := 33.0

@onready var label: Label = $Panel/Label


func say(line: String) -> void:
	label.text = line
	label.visible_ratio = 0.0


func is_typing() -> bool:
	return label.visible_ratio < 1.0


func finish() -> void:
	label.visible_ratio = 1.0


func _process(delta: float) -> void:
	if is_typing():
		label.visible_ratio += CHARS_PER_SECOND * delta / maxf(label.text.length(), 1.0)
