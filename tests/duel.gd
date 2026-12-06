extends SceneTree

var game
var failed := false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print(("PASS " if ok else "FAIL ")+message)
	if not ok:
		failed = true

func cast_card(i: int) -> void:
	game.deck[i].pressed.emit()
	check(game.card == i,"abre carta %d" % i)
	game.choose(str(game.CARDS[i][1]))
	game.choose(str(game.CARDS[i][2]))

func simulate() -> void:
	for i in range(9000):
		if not game.playing:
			return
		game._physics_process(1.0/60.0)
		if i%40 == 0:
			await process_frame

func run() -> void:
	game = load("res://Bridge.tscn").instantiate()
	game.save_path = "user://duel-qa-%s.cfg" % OS.get_process_id()
	var test_save: String = game.save_path
	root.add_child(game)
	game.set_physics_process(false)
	game.start()
	check(game.integrity == 6 and game.wave == 0,"estado inicial")
	game.select_card(0)
	game.choose("Mend")
	check(not game.verb_ok and game.hero == null,"palavra incorreta permite nova tentativa")
	game.close_composer()
	cast_card(0)
	game.select_card(2)
	var before: float = game.spawn_time
	game._physics_process(0.1)
	check(is_equal_approx(before-game.spawn_time,0.018),"montagem em câmera lenta")
	game.toggle_tempo()
	before = game.spawn_time
	game._physics_process(0.1)
	check(is_equal_approx(before-game.spawn_time,0.1),"montagem em tempo real")
	game.close_composer()
	await simulate()
	check(not game.playing and game.integrity <= 0,"segurar apenas a ponte permite derrota")
	game.start()
	cast_card(0)
	cast_card(2)
	await simulate()
	check(not game.playing and game.integrity > 0 and game.wave == 2,"perseguição vence as três ondas")
	check(game.unlocked,"vitória concede Repulsão")
	game.start()
	cast_card(0)
	game.spawn_fox()
	game.foes[0].position.x = 2
	cast_card(5)
	check(game.foes[0].position.x > 4 and game.deck[5].disabled,"repulsão afasta e entra em recarga")
	game.integrity = 2
	cast_card(4)
	check(game.integrity == 4 and game.deck[4].disabled,"cura e recarga")
	cast_card(1)
	check(game.stance == 1,"ordem de proteção")
	cast_card(3)
	check(game.stance == 3,"ordem de resistência")
	game.free()
	game = load("res://Bridge.tscn").instantiate()
	game.save_path = test_save
	root.add_child(game)
	check(game.unlocked,"coleção restaurada do perfil")
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save))
	await process_frame
	await process_frame
	quit(1 if failed else 0)
