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

func press_named(pane: Control, title: String) -> void:
	for child in pane.get_children():
		if child is Button and child.text == title:
			check(not child.disabled, "botão disponível: "+title)
			child.pressed.emit()
			return
	check(false, "botão encontrado: "+title)

func check_recon() -> void:
	check(game.lesson_panel != null, "lição aparece após a invocação")
	press_named(game.lesson_panel,"▶  The foxes can't cross the bridge.")
	check(game.lesson_voice.playing, "lição toca a narração em inglês")
	var before: float = game.spawn_time
	game._physics_process(1.0)
	check(is_equal_approx(game.spawn_time,before), "lição pausa a chegada da onda")
	press_named(game.lesson_panel,"Continuar para a onda")
	check(not game.lesson_voice.playing, "áudio para ao voltar ao duelo")

	game.recon_button.pressed.emit()
	check(game.card == game.RECON, "abre Reconhecimento antes da onda")
	game._physics_process(0.1)
	check(is_equal_approx(before-game.spawn_time,0.018), "Reconhecimento usa a câmera lenta")
	press_named(game.composer,"the foxes")
	press_named(game.composer,"Can")
	press_named(game.composer,"cross the bridge?")
	press_named(game.composer,"Fazer pergunta")
	var encontrou_dica := false
	for child in game.composer.get_children():
		if child is Label and child.text.contains("Can antes"):
			encontrou_dica = true
	check(game.card == game.RECON and encontrou_dica and game.question_blocks.size() == 3, "explica a inversão sem descartar os blocos")
	press_named(game.composer,"the foxes  ×")
	press_named(game.composer,"cross the bridge?  ×")
	press_named(game.composer,"the foxes")
	press_named(game.composer,"cross the bridge?")
	press_named(game.composer,"Fazer pergunta")
	check(game.banner.text.contains("Yes, they can.") and game.recon_button.disabled, "revela a passagem central uma vez por onda")
	game._physics_process(game.spawn_time+0.01)
	check(game.foes.size() == 1 and is_zero_approx(game.foes[0].position.z), "a onda usa a passagem anunciada")
	game._physics_process(0.01)
	check(game.recon_button.disabled, "a carta fica indisponível durante a onda")

func check_rematch_recon() -> void:
	check(game.rematch and game.lesson_panel == null, "a revanche começa sem repetir a lição")
	press_named(game.recon_button.get_parent(),"Reconhecimento\nPergunta · Can")
	press_named(game.composer,"Can")
	press_named(game.composer,"the guardian")
	press_named(game.composer,"reach the crystal?")
	press_named(game.composer,"Fazer pergunta")
	check(game.banner.text.contains("Yes, it can.") and game.banner.text.contains("Caminhos laterais"), "a pergunta nova informa recuo e rota")
	game._physics_process(game.spawn_time+0.01)
	check(game.foes.size() == 1 and not is_zero_approx(game.foes[0].position.z), "a revanche usa os caminhos laterais anunciados")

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
	game.bridge_wave = 0
	cast_card(0)
	check_recon()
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
	game.bridge_wave = 1
	cast_card(0)
	cast_card(2)
	await simulate()
	check(not game.playing and game.integrity > 0 and game.wave == 2,"perseguição vence as três ondas")
	check(game.unlocked,"vitória concede Repulsão")
	press_named(game.sheet,"Jogar revanche")
	game.bridge_wave = 1
	cast_card(0)
	check_rematch_recon()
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
	game.start()
	cast_card(0)
	if game.slow:
		game.toggle_tempo()
	game.recon_button.pressed.emit()
	game._physics_process(game.spawn_time+0.01)
	check(game.card == -1 and game.spawned == 1, "montagem em tempo real termina quando a onda chega")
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
