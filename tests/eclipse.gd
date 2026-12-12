extends SceneTree

const EclipseBoss := preload("res://EclipseBoss.gd")

class TestGame extends "res://Bridge.gd":
	func _ready() -> void:
		add_child(arena)
		arena.add_child(incoming)
		add_child(sound)
		add_child(lesson_voice)
		var layer := CanvasLayer.new()
		add_child(layer)
		layer.add_child(hud)
		hud.add_child(battle_ui)

var game
var failures := 0
var results: Array[int] = []

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	print(("PASS " if condition else "FAIL ") + message)
	if not condition:
		failures += 1

func open_boss(round_index: int, preview := false) -> EclipseBoss:
	var boss := EclipseBoss.new()
	boss.preview = preview
	game.place(game.hud,boss,0,0,1280,720)
	boss.build(game,round_index,func(result: int):
		results.append(result)
		boss.queue_free()
	)
	return boss

func make_phrase(boss: EclipseBoss, words: Array) -> void:
	while not boss.slots[0].disabled:
		boss.slots[0].pressed.emit()
	for word in words:
		var found := false
		for choice in boss.choices:
			if choice.text == word and not choice.disabled:
				choice.pressed.emit()
				found = true
				break
		check(found,"bloco disponível · " + word)
	check(not boss.submit.disabled,"frase editada pode ser confirmada")

func continue_from_result(boss: EclipseBoss) -> void:
	for panel in boss.get_children():
		for control in panel.get_children():
			if control is Button and control.text == "Continuar":
				control.pressed.emit()
				return
	check(false,"botão Continuar aparece no resultado")

func test_victory() -> void:
	var boss := open_boss(0,true)
	check(not game.unlocked and not game.playing and not game.battle_ui.visible,"abre com perfil novo e pausa o duelo anterior")
	check(boss.progress.text.contains("Invocação") and boss.guardian == null,"primeiro turno indica a Invocação")
	check(boss.submit.disabled,"bloqueia frase incompleta")
	var button := boss.choices[0]
	var font := button.get_theme_font("font")
	var font_size := button.get_theme_font_size("font_size")
	var words_fit := true
	for situations in boss.EXERCISES:
		for item in situations:
			for word in item[1] + item[2]:
				words_fit = words_fit and font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x < 176
	check(words_fit,"todos os blocos das três variantes cabem nos botões")
	make_phrase(boss,["cross","I","the bridge","at dawn"])
	boss.submit.pressed.emit()
	check(boss.stability == 3 and boss.blocks.size() == 4 and boss.submit.disabled and boss.turn == 0,
		"primeiro erro mantém a frase editável e impede enviar a mesma resposta")
	boss.hint.pressed.emit()
	check(boss.feedback.text.contains("Bloco 1"),"dica localiza o primeiro bloco errado")
	boss.hint.pressed.emit()
	check(boss.feedback.text.contains("I cross the bridge at dawn.") and boss.stability == 3,
		"modelo pode ser consultado de graça")
	make_phrase(boss,["I","cross","the bridge","at dawn"])
	boss.submit.pressed.emit()
	check(is_instance_valid(boss.guardian) and boss.animating,"frase de rotina traz o Guardião à arena")
	await create_timer(0.95).timeout
	check(boss.turn == 1 and boss.progress.text.contains("Repulsão"),"segundo turno pede Repulsão")
	var before := boss.fox.position.x
	make_phrase(boss,["Can","you","watch","the bridge"])
	boss.submit.pressed.emit()
	await create_timer(0.96).timeout
	check(boss.turn == 2 and boss.fox.position.x > before and boss.progress.text.contains("Barreira"),
		"pedido correto afasta a raposa e chega à Barreira")
	make_phrase(boss,["Lia","doesn't","guard","the gate"])
	boss.submit.pressed.emit()
	check(boss.stage.barrier.active,"negação contextual ergue a Barreira")
	await create_timer(1.35).timeout
	check(boss.finished and boss.status.text == "Vitória" and results.is_empty(),"vitória mostra o resultado antes de continuar")
	var outcome := boss.find_child("Outcome",true,false) as Label
	check(outcome != null and outcome.text == "O Guardião se lembrou da voz da Deusa das Palavras.",
		"vitória de teste não anuncia avanço na campanha")
	continue_from_result(boss)
	check(results == [1] and boss.stage.get_parent() == null,"vitória devolve 1 e retira os atores e efeitos da arena")
	await process_frame

func test_defeat() -> void:
	var boss := open_boss(1)
	check(boss.prompt.text.contains("limpa o cristal"),"repetição troca a situação de Invocação")
	for words in [
		["I","clean","the crystal","every morning"],
		["We","clean","the gate","every morning"],
		["clean","We","the crystal","every morning"],
		["every morning","We","clean","the crystal"]
	]:
		make_phrase(boss,words)
		boss.submit.pressed.emit()
		if boss.animating:
			await create_timer(0.57).timeout
	check(boss.finished and boss.stability == 0 and boss.turn == 0 and boss.status.text == "Derrota",
		"repetidos erros distintos esgotam o cristal sem avançar o turno")
	continue_from_result(boss)
	check(results == [1,0] and boss.stage.get_parent() == null,"derrota devolve 0 e retira a arena do chefe")
	await process_frame

func test_exit() -> void:
	var boss := open_boss(2)
	make_phrase(boss,["I","light","the lantern","at night"])
	boss.submit.pressed.emit()
	check(boss.animating,"efeitos em andamento antes de sair")
	boss.exit.pressed.emit()
	check(results == [1,0,-1] and boss.stage.get_parent() == null,"saída durante a animação devolve -1 e retira a arena")
	await process_frame
	check(not is_instance_valid(boss) and game.arena.actors.is_empty() and not game.arena.barrier.active,
		"saída não deixa atores nem barreira no palco da campanha")
	check(not game.unlocked and not game.journey_practiced and not FileAccess.file_exists(game.save_path),
		"modo direto preserva coleção e progresso")

func run() -> void:
	game = TestGame.new()
	game.save_path = "user://eclipse-qa-%s.cfg" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	await test_victory()
	await test_defeat()
	await test_exit()
	game.free()
	await process_frame
	quit(1 if failures else 0)
