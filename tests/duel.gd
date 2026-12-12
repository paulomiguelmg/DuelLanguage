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
	if game.uses_varied_phrases():
		for slot in game.varied_exercise.slots:
			press_named(game.composer,slot[0])
		press_named(game.composer,"Confirmar frase")
		return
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

func make_barrier_phrase() -> void:
	press_named(game.composer,"The guardian")
	press_named(game.composer,"can")
	press_named(game.composer,"block the foxes.")
	press_named(game.composer,"Erguer barreira")

func check_target_trial() -> void:
	press_named(game.sheet,"Desafio da Barreira: ponte ou cristal?")
	var trial = game.get_child(-1)
	check(not game.lesson_panel.visible and trial.guided,"abre ensaio opcional")
	press_named(trial.controls,"Ouvir modelo")
	check(game.lesson_voice.playing,"áudio do alvo sorteado")
	for round_index in range(2):
		for correct in [false,true]:
			press_named(trial.controls,"protects")
			press_named(trial.controls,"The guardian")
			press_named(trial.controls,"the bridge.")
			press_named(trial.controls,"Erguer muralha")
			check(not trial.running and not game.arena.barrier.active,"ordem inválida permite edição")
			for i in range(3):
				press_named(trial.controls,"Desfazer")
			var target: int = trial.mission if correct else 1 - trial.mission
			for word in ["The guardian","protects",trial.TARGETS[target]]:
				press_named(trial.controls,word)
			press_named(trial.controls,"Erguer muralha")
			check(trial.running and game.arena.barrier.position == game.arena.ground(Vector3(trial.WALL_X[target],0,0)), "a frase posiciona a muralha no alvo escolhido")
			trial._physics_process(10)
			var hit: bool = not game.arena.barrier.impacts.is_empty()
			check(not trial.running and hit == (target == 1 or trial.mission == 0),"raposa só colide com uma muralha à sua frente")
			if not correct:
				press_named(trial.controls,"Repetir situação")
		if round_index == 0:
			var first: int = trial.mission
			press_named(trial.controls,"Próximo desafio")
			check(trial.mission != first and not trial.guided,"novo cenário exige escolher sem modelo")
	press_named(trial.controls,"Voltar ao Pátio")
	check(game.lesson_panel.visible and not game.arena.barrier.active,"retorno limpa o teste")
	press_named(game.lesson_panel,"Santuário")

func check_training() -> void:
	press_named(game.sheet,"Treinar")
	check(game.lesson_panel != null and not game.playing, "Treino está separado do duelo")
	press_named(game.lesson_panel,"▶  The guardian can block the foxes.")
	check(game.lesson_voice.playing, "Treino toca o modelo em inglês")
	press_named(game.lesson_panel,"Praticar a carta")
	check(not game.lesson_voice.playing, "a narração para ao abrir a prática")
	press_named(game.composer,"can")
	press_named(game.composer,"The guardian")
	press_named(game.composer,"block the foxes.")
	press_named(game.composer,"Erguer barreira")
	var correct_hint := false
	for child in game.composer.get_children():
		if child is Label and child.text.contains("Comece com The guardian"):
			correct_hint = true
	check(correct_hint and game.phrase_blocks.size() == 3, "prática dá uma dica e mantém a frase para correção")
	press_named(game.composer,"can  ×")
	press_named(game.composer,"block the foxes.  ×")
	press_named(game.composer,"can")
	press_named(game.composer,"block the foxes.")
	press_named(game.composer,"Erguer barreira")
	check(game.drill_foxes.is_empty(), "aguarda o toque para soltar as raposas")
	press_named(game.drill_controls,"Soltar raposas")
	check(game.drill_foxes.size()==2 and not game.playing,"duas raposas no treino")
	press_named(game.drill_controls,"Erguer barreira")
	game._physics_process(2.5)
	check(game.arena.barrier.active and game.integrity==6,"treino bloqueia sem dano ao cristal")
	press_named(game.drill_controls,"Repetir")
	check(game.drill_foxes.is_empty() and game.barrier_time==0,"repetição limpa o poder")
	press_named(game.drill_controls,"Voltar ao treino")
	press_named(game.lesson_panel,"Santuário")
	check(game.sheet.visible and game.lesson_panel == null, "Treino volta ao menu da Ponte")

func check_battle_barrier() -> void:
	check(game.lesson_panel == null and game.deck[game.BARRIER].disabled == false, "Invocação começa o combate sem aula")
	game.deck[game.BARRIER].pressed.emit()
	check(game.card == game.BARRIER, "a carta abre depois da invocação")
	make_barrier_phrase()
	check(game.arena.barrier.visible and game.barrier_time == 4.0, "frase correta ergue uma barreira visível de quatro segundos")
	check(game.deck[game.BARRIER].disabled and game.barrier_cooldown == 12.0, "a carta entra em recarga de doze segundos")
	game.select_card(1)
	check(game.composer.get_global_rect().end.y < game.arena.barrier.position.y-100, "outra carta deixa a barreira à vista")
	game.choose("Guard")
	game.choose("the crystal")
	check(game.arena.barrier.active and game.deck[game.BARRIER].get_node("Caption").text == "Ativa · 4s", "ordem de proteção preserva a barreira e indica a duração")
	game.spawn_fox()
	game.spawn_fox()
	game.spawn_time = 99.0
	game.stance = 1
	check(game.arena.barrier.position == game.arena.ground(Vector3(game.BARRIER_X,0,0))
		and absf(game.BARRIER_X) < 1.0, "a base da barreira coincide com o meio da ponte")
	game.foes[0].position = Vector3(game.BARRIER_STOP_X+0.25,0.18,0)
	game.foes[1].position = Vector3(game.barrier_stop_for_lane(1.65)+0.25,0.18,1.65)
	game._physics_process(0.5)
	check(is_equal_approx(game.foes[0].position.x,game.BARRIER_STOP_X) and is_equal_approx(game.foes[1].position.x,game.barrier_stop_for_lane(1.65)), "a barreira segura as raposas no centro e na lateral")
	check(game.integrity == 6, "a barreira impede dano nesse intervalo")
	check(game.arena.barrier.impacts.size() == 2 and not is_equal_approx(game.arena.barrier.impacts[0].x,game.arena.barrier.impacts[1].x), "cada colisão ilumina sua própria faixa")
	game._physics_process(3.5)
	check(game.arena.barrier.impacts.size() == 2, "raposas paradas não repetem o impacto a cada quadro")
	check(not game.arena.barrier.active and is_equal_approx(game.foes[0].position.x,game.BARRIER_STOP_X), "a barreira conclui o bloqueio aos quatro segundos")
	game._physics_process(0.1)
	check(game.foes[0].position.x < game.BARRIER_STOP_X, "as raposas retomam o avanço ao fim da barreira")
	check(game.deck[game.BARRIER].disabled, "a recarga continua após a barreira sumir")
	for fox in game.foes:
		fox.position.x = 8.5
	game._physics_process(game.barrier_cooldown)
	check(not game.deck[game.BARRIER].disabled, "a carta fica disponível ao completar doze segundos")
	game.start()
	check(not game.arena.barrier.visible and game.barrier_cooldown == 0.0 and game.foes.is_empty(), "reiniciar limpa a barreira e a recarga")

func check_guardian_turn() -> void:
	game.start()
	cast_card(0)
	game.spawn_time = 99
	for i in range(12):
		game._physics_process(1.0/60.0)
	var approach: float = game.guardian_velocity.x
	game.resolve_card(1)
	game._physics_process(1.0/60.0)
	check(approach > game.guardian_velocity.x and game.guardian_velocity.x > 0,"trocar de ordem freia a corrida antes da volta")
	for i in range(30):
		game._physics_process(1.0/60.0)
	check(game.guardian_velocity.x < 0 and game.facing > 0,"Guardião recua para o cristal mantendo o escudo para a ponte")
	var gait: ShaderMaterial = game.hero.get_node("Art/Sprite").material
	var phase_before: float = gait.get_shader_parameter("stride")
	game._physics_process(1.0/60.0)
	check(gait.get_shader_parameter("stride") < phase_before,"passada acompanha o recuo")
	for i in range(150):
		game._physics_process(1.0/60.0)
	check(game.hero.position.is_equal_approx(game.GUARD_POST) and game.guardian_velocity.is_zero_approx(),"Guardião para no posto de defesa")
	check(is_zero_approx(gait.get_shader_parameter("pace")),"botas em repouso no posto")
	game.spawn_fox()
	var fox: Node3D = game.foes[0]
	# Use a distant lane so the fox can cross without starting a shield hit.
	fox.position = game.hero.position + Vector3(0.45,0,5.0)
	var sprite: Sprite2D = game.hero.get_node("Art/Sprite")
	game._physics_process(0.15)
	check(not sprite.flip_h and fox.position.x > game.hero.position.x,"mantém a frente enquanto a raposa se aproxima")
	game._physics_process(0.5)
	check(sprite.flip_h and fox.position.x < game.hero.position.x,"vira o escudo quando a raposa passa pelo Guardião")

func check_shield_facing(side: float) -> void:
	game.start()
	cast_card(0)
	game.resolve_card(2)
	game.spawn_time = 99.0
	game.spawn_fox()
	var fox: Node3D = game.foes[0]
	fox.position = game.hero.position + Vector3(side,0,0)
	fox.set_meta("hp",1)
	game.facing = -side
	game._physics_process(1.0/60.0)
	var sprite: Sprite2D = game.hero.get_node("Art/Sprite")
	check(game.attack_target == fox and sprite.flip_h == (side < 0),"escudo aponta para a raposa ao iniciar")
	# The next order points away from the hit as soon as the fox disappears.
	game.resolve_card(1 if side > 0 else 3)
	var kept_direction := true
	for tick in range(20):
		game._physics_process(1.0/60.0)
		kept_direction = kept_direction and sprite.flip_h == (side < 0)
	check(game.kills == 1 and kept_direction,"mantém o escudo voltado ao impacto até recolher")

func check_guardian_hit() -> void:
	game.start()
	game.bridge_wave = 0
	cast_card(0)
	cast_card(2)
	game.spawn_fox()
	game.spawn_time = 99.0
	var fox: Node3D = game.foes[0]
	fox.position = game.hero.position+Vector3(1.15,0,0)
	game._physics_process(1.0/60.0)
	check(game.attack_target == fox and fox.get_meta("hp") == 2,"guardião prepara o golpe antes de causar dano")
	var planted: Vector3 = game.hero.position
	for i in range(7):
		game._physics_process(1.0/60.0)
	check(game.hero.position.is_equal_approx(planted),"golpe de contato mantém os pés no lugar")
	for i in range(2):
		game._physics_process(1.0/60.0)
	check(fox.get_meta("hp") == 1 and game.attack_target == null,"contato tira um ponto de vida uma única vez")
	var before_recoil := fox.position.x
	for i in range(6):
		game._physics_process(1.0/60.0)
	check(fox.position.x > before_recoil and fox.get_meta("hp") == 1,"raposa recua sem sofrer dano contínuo")
	for i in range(100):
		if not game.foes.has(fox):
			break
		game._physics_process(1.0/60.0)
	check(game.foes.is_empty() and game.kills == 1,"segundo impacto derrota a raposa e registra uma baixa")

func check_everyday_alternatives() -> void:
	var affirm: Dictionary = game.PhraseChallenge.exercise(0,true,0)
	var request: Dictionary = game.PhraseChallenge.exercise(5,true,0)
	var first: Array[String] = ["I","do homework","after school"]
	var second: Array[String] = ["We","play soccer","after school"]
	var door: Array[String] = ["Can","you","open","the door"]
	var window: Array[String] = ["Can","you","open","the window"]
	check(game.PhraseChallenge.accepts(first,affirm.slots) and game.PhraseChallenge.accepts(second,affirm.slots),"rotinas diferentes ativam a mesma carta")
	check(game.PhraseChallenge.accepts(door,request.slots) and game.PhraseChallenge.accepts(window,request.slots),"pedidos diferentes resolvem a situação da sala abafada")

	var alternate_round: Dictionary = game.PhraseChallenge.exercise(5,false,2)
	var water: Array[String] = ["Can","you","pass","the water"]
	var juice: Array[String] = ["Can","you","pass","the juice"]
	var mixed_up: Array[String] = ["Can","pass","you","the water"]
	check(game.PhraseChallenge.accepts(water,alternate_round.slots) and game.PhraseChallenge.accepts(juice,alternate_round.slots),"novo pedido aceita dois alvos naturais")
	check(not game.PhraseChallenge.accepts(mixed_up,alternate_round.slots),"novo banco rejeita verbo antes do sujeito")

func check_journey_practice() -> void:
	press_named(game.sheet,"1")
	game.sheet.action.pressed.emit()
	press_named(game.composer,"Invocação")
	for word in ["play soccer","We","after school"]:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	check(game.hero == null and game.varied_attempts == 1 and not game.journey_practiced,"tutorial mantém a edição e não ativa a carta com erro")
	for index in range(3):
		game.remove_varied_block(0)
	for word in ["We","play soccer","after school"]:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	check(game.hero != null and not game.journey_practiced,"a afirmação invoca o Guardião sem pular o pedido")
	press_named(game.composer,"Praticar pergunta")
	for word in ["Can","you","open","the door"]:
		press_named(game.composer,word)
	press_named(game.composer,"Usar Repulsão")
	check(game.foes.size() == 1 and not game.unlocked,"o tutorial empresta Repulsão sem conceder a carta")
	press_named(game.composer,"Continuar jornada")
	check(game.journey_practiced and game.sheet.title.text == "Ponte de Tinta","Pátio abre a Ponte sem passar pelo menu")

func check_varied_phrases() -> void:
	check(game.journey_practiced and game.sheet.title.text == "Revanche da Ponte","vitória na Ponte volta direto à revanche no mapa")
	game.sheet.action.pressed.emit()
	game.deck[0].pressed.emit()
	var first_prompt: String = game.varied_exercise.prompt
	var correct: Array[String] = []
	for slot in game.varied_exercise.slots:
		correct.append(slot[0])
	for word in [correct[1],correct[0],correct[2]]:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	check(game.hero == null and game.phrase_blocks.size() == 3,"ordem errada permite corrigir antes de invocar")
	press_named(game.composer,"Confirmar frase")
	var feedback_found := false
	for child in game.composer.get_children():
		if child is Label and child.text.begins_with("Revise o bloco 1."):
			feedback_found = true
	check(feedback_found and game.phrase_blocks.size() == 3,"a segunda pista localiza o primeiro bloco fora de ordem")
	check(game.varied_exercise.prompt == first_prompt,"erro mantém a situação")
	for word in [correct[1],correct[0],correct[2]]:
		press_named(game.composer,word+"  ×")
	for word in correct:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	check(is_instance_valid(game.hero),"frase cotidiana invoca o Guardião")
	game.deck[5].pressed.emit()
	for word in ["Can","you","hold","my bag"]:
		press_named(game.composer,word)
	press_named(game.composer,"Preparar Repulsão")
	check(game.repel_charge == game.RepelCharge.READY and game.deck[5].disabled,"Repulsão espera a chegada das raposas")
	cast_card(2)
	for tick in range(210):
		if game.spawned == 1:
			break
		game._physics_process(1.0/60)
	check(game.spawned == 1 and game.incoming.visible and not game.deck[5].disabled,"batedora abre uma escolha antes da chegada do grupo")
	for tick in range(300):
		if game.spawned == 4:
			break
		game._physics_process(1.0/60)
	check(game.spawned == 4 and not game.incoming.visible,"três raposas entram após o aviso")
	for tick in range(240):
		if not game.foes.is_empty() and game.foes.back().position.x <= 3.0:
			break
		game._physics_process(1.0/60)
	var positions := {}
	for fox in game.foes:
		positions[fox] = fox.position.x
	game.deck[5].pressed.emit()
	var displaced := 0
	for fox in game.foes:
		if fox.position.x > positions[fox]:
			displaced += 1
	check(displaced >= 3 and game.deck[5].disabled and game.repel_charge == game.RepelCharge.SPENT,"Repulsão gasta uma carga para afastar o grupo")
	await simulate()
	check(game.wave == 0 and game.spawned == 4 and not game.playing and game.integrity > 0,"a revanche encerra após uma onda")
	check(game.journey_rematch_won,"vitória registra a etapa da revanche")
	check(game.sheet.title.text == "Margem do Rio","vitória na revanche destaca a próxima fase")
	game.sheet.select_stop(2)
	game.sheet.action.pressed.emit()
	game.deck[0].pressed.emit()
	check(game.varied_exercise.prompt != first_prompt,"a revanche seguinte troca o vocabulário")
	game.finish(false)
	check(game.sheet.title.text.begins_with("Revanche da Ponte"),"derrota volta à fase que pode ser repetida")

func check_river_phase() -> void:
	game.sheet.select_stop(3)
	game.sheet.action.pressed.emit()
	for word in ["We","don't","drive","on Sundays"]:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	press_named(game.composer,"Próxima ficha")
	var item: Dictionary = game.varied_exercise
	var wrong_helper: Array[String] = ["She","don't","walk","to school"]
	var wrong_form: Array[String] = ["She","doesn't","walks","to school"]
	check(not game.PhraseChallenge.accepts_exercise(wrong_helper,item),"She exige does not")
	check(not game.PhraseChallenge.accepts_exercise(wrong_form,item),"doesn't exige verbo na forma base")
	for word in ["She","doesn't","walk","to school"]:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	press_named(game.composer,"Entrar na arena")
	game._physics_process(2.0)
	check(game.spawned == 0 and not game.varied_exercise.has("model"),"arena espera pela frase inédita sem modelo")
	var plural: Array[String] = ["We","don't","take the bus","on Saturdays"]
	var singular: Array[String] = ["Lia","doesn't","take the bus","on Saturdays"]
	check(game.PhraseChallenge.accepts_exercise(plural,game.varied_exercise) and game.PhraseChallenge.accepts_exercise(singular,game.varied_exercise),"ficha aceita dois sujeitos com auxiliares correspondentes")
	for word in singular:
		press_named(game.composer,word)
	press_named(game.composer,"Confirmar frase")
	check(game.river_charge == game.RepelCharge.READY and not game.arena.barrier.active,"frase prepara a Barreira para disparo manual")
	check(game.PhraseChallenge.river_exercise(2,game.negative_index).slots[2] == ["buy bread"],"a próxima ficha da Margem preserva a negação e muda a ação")
	cast_card(2)
	for tick in range(500):
		if game.spawned == 4 and game.foes.back().position.x < 2.4:
			break
		game._physics_process(1.0/60)
	game.deck[game.BARRIER].pressed.emit()
	check(game.river_charge == game.RepelCharge.SPENT and game.arena.barrier.active and game.deck[game.BARRIER].disabled,"Barreira da Margem dispara uma vez")
	await simulate()
	check(game.journey_river_won and game.sheet.title.text == "Posto de Vigia","vitória na Margem destaca próximo destino")

func run() -> void:
	game = load("res://Bridge.tscn").instantiate()
	game.save_path = "user://duel-qa-%s.cfg" % OS.get_process_id()
	var test_save: String = game.save_path
	root.add_child(game)
	game.set_physics_process(false)
	check(game.sheet.title.text == "Pátio do Guardião","perfil novo começa no Pátio")
	press_named(game.sheet,"3")
	check(game.sheet.action.disabled,"revanche bloqueada antes de desbloquear Repulsão")
	press_named(game.sheet,"4")
	check(game.sheet.action.disabled and game.sheet.action.text == "Conclua a Revanche","Margem bloqueada até vencer a Revanche")
	press_named(game.sheet,"5")
	check(game.sheet.action.disabled and game.sheet.action.text == "Conclua a Margem do Rio","chefe da campanha exige a Margem")
	press_named(game.sheet,"2")
	check(game.sheet.action.disabled,"Ponte bloqueada até concluir o Pátio")
	check_everyday_alternatives()
	check_journey_practice()
	press_named(game.sheet,"Modos de jogo")
	check_target_trial()
	check_training()
	press_named(game.sheet,"Duelar")
	check(game.integrity == 6 and game.wave == 0,"estado inicial")
	var barrier_card: Button = game.deck[game.BARRIER]
	var previous_card: Button = game.deck[game.BARRIER-1]
	check(game.deck.size() == 7 and barrier_card.position.y == previous_card.position.y
		and barrier_card.position.x > previous_card.position.x and barrier_card.visible,
		"Barreira de Tinta aparece na mesma mão das outras seis cartas")
	check(barrier_card.disabled and barrier_card.get_node("Caption").text == "Invoque primeiro",
		"a carta indica como ficar disponível")
	game.select_card(0)
	game.choose("Repair")
	check(not game.verb_ok and game.hero == null,"palavra incorreta permite nova tentativa")
	game.close_composer()
	game.bridge_wave = 0
	cast_card(0)
	check_battle_barrier()
	check_guardian_turn()
	check_shield_facing(1.0)
	check_shield_facing(-1.0)
	check_guardian_hit()
	game.start()
	game.bridge_wave = 0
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
	press_named(game.sheet,"Mapa")
	game.sheet.action.pressed.emit()
	game.bridge_wave = 1
	cast_card(0)
	game.deck[2].pressed.emit()
	var chase_prompt: String = game.varied_exercise.prompt
	game.close_composer()
	game.deck[2].pressed.emit()
	check(game.varied_exercise.prompt == chase_prompt,"reabrir a mesma montagem mantém a situação")
	game.close_composer()
	cast_card(2)
	game.deck[2].pressed.emit()
	check(game.varied_exercise.prompt != chase_prompt,"usar a mesma carta pede uma situação diferente")
	game.close_composer()
	await simulate()
	check(not game.playing and game.integrity > 0 and game.wave == 2,"perseguição vence as três ondas")
	check(game.unlocked,"vitória concede Repulsão")
	await check_varied_phrases()
	await check_river_phase()

	press_named(game.sheet,"Modos de jogo")
	press_named(game.sheet,"Treinar")
	press_named(game.lesson_panel,"Repulsão")
	press_named(game.lesson_panel,"▶  The guardian can push the foxes back.")
	press_named(game.lesson_panel,"Praticar a carta")
	for word in game.REPEL_WORDS:
		press_named(game.composer,word)
	press_named(game.composer,"Repelir")
	press_named(game.drill_controls,"Soltar raposas")
	var crossed_x: float = game.drill_foxes[0].position.x
	press_named(game.drill_controls,"Repelir")
	check(crossed_x < game.BARRIER_X and game.drill_foxes[0].position.x > crossed_x, "Repulsão recupera terreno no Pátio")
	press_named(game.drill_controls,"Voltar ao treino")
	press_named(game.lesson_panel,"Santuário")
	press_named(game.sheet,"Duelar")
	game.bridge_wave = 1
	cast_card(0)
	check(game.lesson_panel == null, "a revanche entra direto no duelo")
	game.spawn_fox()
	game.foes[0].position.x = 2
	game.deck[5].pressed.emit()
	for word in game.REPEL_WORDS:
		press_named(game.composer,word)
	press_named(game.composer,"Repelir")
	check(game.foes[0].position.x > 4 and game.deck[5].disabled,"repulsão afasta e entra em recarga")
	game.integrity = 2
	cast_card(4)
	check(game.integrity == 4 and game.deck[4].disabled,"cura e recarga")
	cast_card(1)
	check(game.stance == 1,"ordem de proteção")
	cast_card(3)
	check(game.stance == 3,"ordem de resistência")
	# Give the audio thread time to release the previous lesson playback.
	await create_timer(0.15).timeout
	game.free()
	game = load("res://Bridge.tscn").instantiate()
	game.save_path = test_save
	root.add_child(game)
	check(game.unlocked,"coleção restaurada do perfil")
	check(game.routine_index == 5 and game.request_index == 1 and game.negative_index == 1,"os bancos continuam da próxima situação ao reabrir")
	check(game.journey_practiced and game.journey_rematch_won and game.journey_river_won and game.sheet.title.text == "Posto de Vigia","progresso permanece ao reabrir o jogo")
	game.start()
	cast_card(0)
	game.wave = 1
	game.spawn_time = 0
	game._physics_process(0.01)
	check(game.spawned == 1 and game.incoming.visible,"portal anuncia o grupo após a batedora")
	game._physics_process(4.51)
	check(game.spawned == 2 and not game.incoming.visible,"primeiro reforço encerra o aviso")
	game._physics_process(0.56)
	game._physics_process(0.56)
	check(game.spawned == 4,"três reforços entram juntos na segunda onda")
	game.free()
	var legacy := ConfigFile.new()
	legacy.set_value("collection","repel",true)
	legacy.set_value("settings","custom",42)
	legacy.save(test_save)
	game = load("res://Bridge.tscn").instantiate()
	game.save_path = test_save
	root.add_child(game)
	press_named(game.sheet,"3")
	check(game.unlocked and not game.journey_practiced and not game.sheet.action.disabled,"perfil antigo mantém Repulsão sem marcar Pátio como concluído")
	check(game.save_profile() and legacy.load(test_save) == OK and legacy.get_value("settings","custom") == 42,"gravar progresso preserva outras chaves do perfil")
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save))
	await process_frame
	await process_frame
	quit(1 if failed else 0)
