extends SceneTree
## Hızlı testler: ./agent-check çalıştırır. Çıkış kodu 0 = geçti.
## Çözülebilirlik testi, oyuncunun kendi hamleleriyle (yürü, al, kes, bırak) her bulmacayı bitirir.

var failed := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await _test_scenes_load()
	await _test_rules()
	for i in range(1, 6):
		await _test_solvable(i)
	print("TESTLER: %s" % ("GECTI" if failed == 0 else "%d HATA" % failed))
	quit(0 if failed == 0 else 1)


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("HATA: " + what)


func _test_scenes_load() -> void:
	for dir in ["res://scenes", "res://scenes/waves"]:
		for file in DirAccess.get_files_at(dir):
			if file.ends_with(".tscn"):
				var scene: PackedScene = load(dir.path_join(file))
				check(scene != null, "%s yuklenmedi" % file)
				if scene:
					var node := scene.instantiate()
					root.add_child(node)
					await process_frame
					node.queue_free()
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/intro.tscn", "ana sahne")


func _setup(number: int) -> Array:
	var wave: Wave = load("res://scenes/waves/wave_%d.tscn" % number).instantiate()
	var player: Player = load("res://scenes/player.tscn").instantiate()
	var knife: Node2D = load("res://scenes/knife.tscn").instantiate()
	for node in [wave, player, knife]:
		root.add_child(node)
	player.start(wave, knife, Vector2i(3, 6), Vector2i(5, 6))
	return [wave, player, knife]


func _clear(nodes: Array) -> void:
	for node in nodes:
		node.queue_free()


## `at` karesine `facing` yönüne bakarak varır.
func _go(player: Player, at: Vector2i, facing: Vector2i) -> void:
	var before := at - facing
	while player.cell.x != before.x:
		player.step(Vector2i(signi(before.x - player.cell.x), 0))
	while player.cell.y != before.y:
		player.step(Vector2i(0, signi(before.y - player.cell.y)))
	player.step(facing)
	check(player.cell == at and player.facing == facing, "yuruyus %s" % at)


## Hedef kareye bakan, haritada kalan bir duruş bulur. `also`: durulan kare bu kadar kaydırılınca da haritada kalmalı.
func _stand(target: Vector2i, dirs: Array, also := Vector2i.ZERO) -> Vector2i:
	for dir: Vector2i in dirs:
		var at := target - dir
		if Wave.GRID.has_point(at) and Wave.GRID.has_point(at - dir) and Wave.GRID.has_point(at + also):
			return dir
	check(false, "durus yok %s" % target)
	return Vector2i.ZERO


func _test_rules() -> void:
	var nodes := _setup(1)
	var wave: Wave = nodes[0]
	var player: Player = nodes[1]
	var wins := [0]
	wave.solved.connect(func(): wins[0] += 1)
	check(wave.cluster_at(Vector2i(6, 2)).size() == 6, "baslangicta tek obek")

	_go(player, Vector2i(5, 2), Vector2i.RIGHT)
	check(not player.slash(), "bicaksiz kesilmez")
	player.grab_release()
	check(player.held.size() == 6 and wave.blocks.is_empty(), "obek alindi")
	while player.cell.x > 0:
		player.step(Vector2i.LEFT)
	check(wave.targets.values().all(func(t): return not t.is_filled), "tasirken hedef bos")
	while player.cell.y > 1:
		player.step(Vector2i.UP)
	player.grab_release()
	check(player.held.is_empty(), "obek birakildi")
	check(wave.targets.values().all(func(t): return t.is_filled), "hedef dolu gorunur")
	check(wins[0] == 0, "tasan obek bulmacayi cozmez")
	player.step(Vector2i.DOWN)
	_go(player, Vector2i(1, 4), Vector2i.UP)
	player.step(Vector2i.UP)
	player.grab_release()
	check(player.held.size() == 6, "obek yeniden alindi")
	check(wave.targets.values().all(func(t): return not t.is_filled), "kaldirinca hedef bosalir")
	while player.cell.y > 0:
		player.step(Vector2i.UP)
	player.grab_release()
	check(player.held.size() == 6, "harita disina birakilmaz")
	_clear(nodes)

	nodes = _setup(1)
	wave = nodes[0]
	check(wave.cut(Vector2i(7, 2), Vector2i.RIGHT), "kenar kesilir")
	check(not wave.cut(Vector2i(7, 2), Vector2i.RIGHT), "ayni kenar iki kez kesilmez")
	check(wave.cluster_at(Vector2i(8, 2)).size() == 1, "kesilen parca ayrilir")
	check(not wave.can_place([Vector2i(6, 2)]), "dolu kareye birakilmaz")
	check(not wave.can_place([Vector2i(-1, 2)]), "disari birakilmaz")
	_clear(nodes)
	await process_frame


func _test_solvable(number: int) -> void:
	var nodes := _setup(number)
	var wave: Wave = nodes[0]
	var player: Player = nodes[1]
	var wins := [0]
	wave.solved.connect(func(): wins[0] += 1)
	_go(player, Vector2i(4, 6), Vector2i.RIGHT)
	player.grab_release()
	check(player.has_knife, "bicak alindi")

	# Bütün bağlantıları bıçakla kes.
	for at: Vector2i in wave.blocks.keys():
		if wave.is_joined(at, Vector2i.DOWN):
			var dir := _stand(at, [Vector2i.RIGHT, Vector2i.LEFT])
			_go(player, at - dir, dir)
			check(player.slash(), "alt kenar %s" % at)
		if wave.is_joined(at, Vector2i.RIGHT):
			if Wave.GRID.has_point(at + Vector2i(0, 2)):
				_go(player, at + Vector2i.DOWN, Vector2i.UP)
			else:
				_go(player, at + Vector2i(1, -1), Vector2i.DOWN)
			check(player.slash(), "sag kenar %s" % at)
	_go(player, Vector2i(12, 7), Vector2i.RIGHT)
	player.grab_release()

	# Parçaları tek tek hedeflere taşı.
	var sources := wave.blocks.keys()
	for target: Vector2i in wave.targets:
		var source: Vector2i = sources.pop_back()
		var dir := _stand(source, Wave.SIDES, target - source)
		_go(player, source - dir, dir)
		player.grab_release()
		check(player.held.size() == 1, "tek parca %s" % source)
		while player.cell.x != target.x - dir.x:
			player.step(Vector2i(signi(target.x - dir.x - player.cell.x), 0))
		while player.cell.y != target.y - dir.y:
			player.step(Vector2i(0, signi(target.y - dir.y - player.cell.y)))
		player.grab_release()
		check(wave.blocks.has(target), "hedefe birakildi %s" % target)
	check(wins[0] == 1, "bulmaca %d cozuldu" % number)
	_clear(nodes)
	await process_frame
