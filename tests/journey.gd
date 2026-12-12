extends SceneTree

var game
var path := "user://journey-qa-%s.cfg" % OS.get_process_id()
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ")+title)
	if not ok:
		failures += 1

func load_game() -> void:
	game = load("res://Bridge.tscn").instantiate()
	game.save_path = path
	root.add_child(game)
	game.set_physics_process(false)

func press(panel: Control, caption: String) -> void:
	for item in panel.get_children():
		if item is Button and item.text == caption and not item.disabled:
			item.pressed.emit()
			return
	check(false,"Botão ausente ou desativado · "+caption)

func solve() -> void:
	for slot in game.varied_exercise.slots:
		press(game.composer,slot.back())
	press(game.composer,"Confirmar frase")

func beat_boss() -> void:
	var boss = game.sheet
	for i in range(3):
		for word in boss.exercise()[1]:
			boss.append_block(boss.tokens.find(word))
		boss.submit.pressed.emit()
		boss.motion.custom_step(3.0)
		await process_frame
	check(boss.finished and boss.stability == 3,"três ações resolvem o chefe")
	press(boss.get_child(-1),"Continuar")
	await process_frame

func play_world(level: int) -> void:
	game.sheet.world_buttons[level].pressed.emit()
	check(not game.sheet.action.disabled,"fase liberada no mundo %d" % level)
	game.sheet.action.pressed.emit()
	check(game.world == level and game.arena.world_light.level == level and game.lesson_panel.visible and game.varied_exercise.has("model"),"história e modelo aparecem no treino")
	var model: String = game.varied_exercise.model
	solve()
	press(game.composer,"Entrar na arena")
	game._physics_process(9.0)
	var target: int = game.WORLD_CARDS[level]
	check(game.playing and game.spawned == 0 and game.awaiting_power,"aguarda a carta sem iniciar a onda")
	for index in range(game.deck.size()):
		check(game.deck[index].disabled == (index != target),"disponibilidade da carta %d no mundo %d" % [index,level])
	game.deck[target].pressed.emit()
	var item: Dictionary = game.varied_exercise
	check(not item.has("model") and not model.begins_with(" ".join([item.slots[0][0],item.slots[1][0],item.slots[2][0]])),"arena muda a frase e retira o modelo")
	for index in range(4):
		press(game.composer,item.distractor if index == 1 else item.slots[index][0])
	press(game.composer,"Confirmar frase")
	game._physics_process(9.0)
	check(game.spawned == 0 and game.varied_attempts == 1 and game.world_rounds[level-1] == 0,"erro mantém a situação sem consumir a carta")
	press(game.composer,"Voltar")
	game.deck[target].pressed.emit()
	check(game.varied_exercise.prompt == item.prompt,"reabrir preserva a mesma situação")
	solve()
	check(not game.awaiting_power and game.world_rounds[level-1] == 1,"a carta inicia a defesa e avança o banco")
	if level == 2:
		check(game.stance == 2,"experiência ativa Perseguição")
	for tick in range(1800):
		if not game.playing:
			break
		game._physics_process(1.0/60.0)
		if level == 3 and game.spawned == 4 and game.river_charge == game.RepelCharge.READY and game.foes.back().position.x < 2.6:
			game.deck[game.BARRIER].pressed.emit()
			check(game.arena.barrier.active and game.river_charge == game.RepelCharge.SPENT,"B2 libera uma Barreira no momento escolhido")
		if tick % 40 == 0:
			await process_frame
	check(not game.playing and game.world_wins[level-1],"vitória na onda do mundo %d" % level)
	await process_frame

func run() -> void:
	load_game()
	press(game.sheet,"Testar chefe")
	await beat_boss()
	check(not game.boss_won and not game.unlocked and not FileAccess.file_exists(path),"vitória no atalho preserva o perfil")
	game.sheet.world_buttons[1].pressed.emit()
	check(game.sheet.action.disabled,"A2 bloqueado até vencer o chefe na campanha")
	game.open_world(3)
	check(game.world == 0,"não entra diretamente em B2 com perfil novo")
	game.journey_practiced = true
	game.unlocked = true
	game.journey_rematch_won = true
	game.journey_river_won = true
	game.show_journey_map()
	game.sheet.action.pressed.emit()
	game.sheet.exit.pressed.emit()
	check(not game.boss_won and game.sheet.selected_stop == 4,"sair do chefe volta ao Posto sem vitória")
	game.sheet.action.pressed.emit()
	await beat_boss()
	check(game.boss_won and game.sheet.selected_stop == 5,"vitória no Posto recomenda o Porto")
	game.sheet.action.pressed.emit()
	press(game.composer,"Mapa")
	check(game.world == 0 and game.arena.world_light.level == 0 and game.sheet.selected_stop == 5,"sair do treino desfaz a iluminação e mantém progresso")
	for level in range(1,4):
		await play_world(level)
	game.free()
	load_game()
	check(game.sheet.statuses.count(true) == 8 and game.boss_round == 1,"oito etapas concluídas após recarregar")
	check(game.world_rounds == [1,1,1],"cada mundo salva sua próxima situação")
	game.open_world(2)
	solve()
	press(game.composer,"Entrar na arena")
	game.deck[2].pressed.emit()
	check(game.varied_exercise.prompt == game.WorldEnglish.exercise(2,false,1).prompt,"revisita com outra pista")
	game.finish(false)
	check(game.sheet.selected_stop == 6 and game.world_wins[1],"derrota ao repetir mantém a vitória registrada")
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await process_frame
	await process_frame
	quit(1 if failures else 0)
