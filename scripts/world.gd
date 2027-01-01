extends Node2D
## Bulmacaları sırayla yükler: çözülünce sonraki, sonuncudan sonra bitiş ekranı.

const WAVES: Array[String] = [
	"res://scenes/waves/wave_1.tscn",
	"res://scenes/waves/wave_2.tscn",
	"res://scenes/waves/wave_3.tscn",
	"res://scenes/waves/wave_4.tscn",
	"res://scenes/waves/wave_5.tscn",
]
const PLAYER_START := Vector2i(3, 6)
const KNIFE_START := Vector2i(5, 6)
const SOLVED_PAUSE := 0.7

var index := 0
var wave: Wave
var cuts := 0
var total_cuts := 0
var finished := false
var _switching := false

@onready var player: Player = $Player
@onready var ghosts: CanvasLayer = $Ghosts


func _ready() -> void:
	player.cut_made.connect(_on_cut_made)
	$End.hide()
	load_wave(0)


func load_wave(new_index: int) -> void:
	index = new_index
	cuts = 0
	if wave:
		wave.queue_free()
	wave = load(WAVES[index]).instantiate()
	$WaveRoot.add_child(wave)
	wave.solved.connect(_on_solved)
	player.start(wave, $Knife, PLAYER_START, KNIFE_START)
	player.active = true
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if finished:
		if event.is_action_pressed("space"):
			get_tree().change_scene_to_file("res://scenes/intro.tscn")
	elif event.is_action_pressed("restart") and not _switching:
		load_wave(index)


func _on_cut_made() -> void:
	cuts += 1
	_update_hud()


func _on_solved() -> void:
	_switching = true
	player.active = false
	total_cuts += cuts
	await get_tree().create_timer(SOLVED_PAUSE).timeout
	await ghosts.fade_in()
	if index + 1 < WAVES.size():
		load_wave(index + 1)
		player.active = false
	else:
		_show_end()
	await ghosts.fade_out()
	player.active = not finished
	_switching = false


func _show_end() -> void:
	finished = true
	$Hud.hide()
	$End/Stats.text = "%d bulmaca, %d kesim" % [WAVES.size(), total_cuts]
	$End.show()


func _update_hud() -> void:
	$Hud/Level.text = "Bulmaca %d / %d      Kesim: %d" % [index + 1, WAVES.size(), cuts]
