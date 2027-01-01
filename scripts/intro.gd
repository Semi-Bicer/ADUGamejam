extends Control
## Açılış ekranı, ardından üç resimlik hikâye. Boşluk ilerletir, Esc atlar.

const LINES: Array[String] = [
	"Bos duvarlari izlerken, aynalarla aran bozukken...",
	"Aynalarin ardinda yine sen, hayaller kurardin...",
	"Sonunda fark ettin, ama gordugun gercek dusmanin...",
]
const FADE_TIME := 0.6

var page := -1
var _fading := false

@onready var pages: Array[TextureRect] = [$Intro1, $Intro2, $Intro3]
@onready var textbox: Control = $Textbox


func _ready() -> void:
	textbox.hide()
	for picture in pages:
		picture.modulate.a = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skip"):
		_start_game()
	elif event.is_action_pressed("space") and not _fading:
		if page >= 0 and textbox.is_typing():
			textbox.finish()
		elif page + 1 < pages.size():
			_next_page()
		else:
			_start_game()


func _next_page() -> void:
	_fading = true
	var old: CanvasItem = $Title if page < 0 else pages[page]
	textbox.hide()
	page += 1
	var tween := create_tween()
	tween.tween_property(old, "modulate:a", 0.0, FADE_TIME)
	tween.tween_property(pages[page], "modulate:a", 1.0, FADE_TIME)
	await tween.finished
	textbox.say(LINES[page])
	textbox.show()
	_fading = false


func _start_game() -> void:
	set_process_unhandled_input(false)
	get_tree().change_scene_to_file("res://scenes/world.tscn")
