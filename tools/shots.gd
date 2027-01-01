extends SceneTree
## tools/shots.sh çalıştırır: oyunu gerçek tuş olaylarıyla oynar ve görüntü alır.
## Intro ve 1. bulmaca tuşlarla oynanır; 2-5 yalnızca açılıp çekilir, 5. kuralla çözülüp bitişe geçilir.

const KEYS := {"U": KEY_UP, "D": KEY_DOWN, "L": KEY_LEFT, "R": KEY_RIGHT, "G": KEY_SPACE, "E": KEY_E}

var out: String


func _init() -> void:
	out = OS.get_cmdline_user_args()[0]
	change_scene_to_file("res://scenes/intro.tscn")
	_run.call_deferred()


func _run() -> void:
	await wait(0.5)
	shot("01_baslik")
	for i in 3:
		await press(KEY_SPACE)
		await wait(1.3)
		await press(KEY_SPACE)
		await wait(0.2)
		shot("0%d_intro%d" % [i + 2, i + 1])
	await press(KEY_SPACE)
	await wait(0.5)
	var world = current_scene
	if world.name != "World":
		print("SORUN: oyun sahnesine gecilmedi")
		quit(1)
		return
	shot("05_bulmaca1")
	# Bıçağı al (5,6), (8,2)'nin soluna ve (7,3)'ün altına git, iki kenarı kes.
	await keys("R G RRRR U")
	shot("06_bicak")
	await keys("L UU")
	shot("07_kesim_isareti")
	await play_cuts(world)
	shot("08_kesildi")
	await carry(world)
	await wait(0.3)
	shot("10_cozuldu")
	await wait(1.6)
	shot("11_gecis")
	await wait(2.0)
	shot("12_bulmaca2")
	if world.index != 1:
		print("SORUN: 2. bulmacaya gecilmedi (index %d)" % world.index)
	for i in range(2, 5):
		world.load_wave(i)
		await wait(0.2)
		shot("%d_bulmaca%d" % [11 + i, i + 1])
	world.wave.solved.emit()
	await wait(4.0)
	shot("16_bitis")
	if not world.finished:
		print("SORUN: bitis ekrani gelmedi")
	await press(KEY_SPACE)
	await wait(0.5)
	if current_scene.name != "Intro":
		print("SORUN: basa donulmedi")
	print("BITTI")
	quit()


func play_cuts(world) -> void:
	# (8,2)|(7,2) arası: (8,2)'nin üstünden aşağı bakarak sol kenar.
	await walk(world, Vector2i(8, 0), Vector2i.DOWN)
	await keys("D E")
	# (7,3)-(7,4) arası: soldan sağa bakarak alt kenar.
	await walk(world, Vector2i(5, 3), Vector2i.RIGHT)
	await keys("R E")
	print("kesim: %d" % world.cuts)
	await walk(world, Vector2i(11, 6), Vector2i.RIGHT)
	await keys("G")


func carry(world) -> void:
	await walk(world, Vector2i(4, 2), Vector2i.RIGHT)
	await keys("R G")
	print("tasinan: %d" % world.player.held.size())
	await keys("LL")
	shot("09_tasima")
	while world.player.cell != Vector2i(0, 1):
		await keys("L" if world.player.cell.x > 0 else "U")
	await keys("G")


func walk(world, to: Vector2i, _dir: Vector2i) -> void:
	while world.player.cell.x != to.x:
		await keys("R" if to.x > world.player.cell.x else "L")
	while world.player.cell.y != to.y:
		await keys("D" if to.y > world.player.cell.y else "U")


func keys(line: String) -> void:
	for letter in line.replace(" ", ""):
		await press(KEYS[letter])
		await wait(0.32 if letter == "E" else 0.2)


func press(code: int) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
		await process_frame


func wait(seconds: float) -> void:
	for i in int(seconds * 60):
		await process_frame


func shot(title: String) -> void:
	root.get_texture().get_image().save_png(out.path_join(title + ".png"))
	print(title)
