extends Control

const Arena := preload("res://Arena.gd")
const PhraseChallenge := preload("res://PhraseChallenge.gd")
const GOLD := Color("#ffd688")
const VIOLET := Color("#d9a4f4")
const MINT := Color("#89f1d4")
const SKY := Color("#a5dfff")
const MAX_STABILITY := 3
const GUARD_POST := Vector3(-4.8,0,0.4)
const FOX_POST := Vector3(4.8,0,0.45)
const ACTIONS := ["Invocação", "Repulsão", "Barreira"]
const ACTION_COLORS := [GOLD,MINT,SKY]
const SUCCESS := [
	"O Guardião reconheceu seu hábito e voltou para a ponte.",
	"O aliado atendeu ao seu pedido. A Repulsão abriu espaço na ponte.",
	"A Barreira desfez a mentira da Raposa do Eclipse."
]
const EXERCISES := [
	[
		["O Guardião sumiu na sombra. Para que ele reconheça você, diga que você atravessa a ponte ao amanhecer.",
			["I","cross","the bridge","at dawn"], ["We","at night"]],
		["O Guardião perdeu sua pista. Para chamá-lo de volta, diga que seu grupo limpa o cristal toda manhã.",
			["We","clean","the crystal","every morning"], ["I","the gate"]],
		["O Guardião precisa reconhecer você na escuridão. Diga que você acende a lanterna à noite.",
			["I","light","the lantern","at night"], ["We","at dawn"]]
	],
	[
		["A raposa se aproxima. Peça ao aliado que vigie a ponte enquanto o Guardião prepara a Repulsão.",
			["Can","you","watch","the bridge"], ["we","the river"]],
		["A raposa viu o caminho até a lembrança. Peça ao aliado que feche o portão enquanto o Guardião reúne forças.",
			["Can","you","close","the gate"], ["open","the door"]],
		["A raposa se escondeu na sombra. Peça ao aliado que erga a lanterna para o Guardião achar o alvo.",
			["Can","you","raise","the lantern"], ["we","lower"]]
	],
	[
		["A raposa diz que Lia guarda o portão, mas ela vigia o rio. Diga que Lia não guarda o portão para desfazer a mentira.",
			["Lia","doesn't","guard","the gate"], ["don't","guards"]],
		["A raposa diz que Leo carrega o cristal, mas ele carrega a lanterna. Diga que Leo não carrega o cristal.",
			["Leo","doesn't","carry","the crystal"], ["don't","carries"]],
		["A raposa diz que vocês atravessam a ponte à noite. Vocês atravessam de dia. Diga que vocês não atravessam à noite.",
			["We","don't","cross the bridge","at night"], ["doesn't","at dawn"]]
	]
]
const HINTS := [
	["Comece por quem tem o hábito. Use I para você ou We para seu grupo.","Diga a ação depois de quem a pratica.","Indique o objeto da ação.","Termine com o horário do hábito."],
	["Comece o pedido com Can.","Use you para se dirigir ao aliado.","Use o verbo da ação que o aliado deve fazer.","Termine dizendo com o que você precisa de ajuda."],
	["Comece por quem foi citado pela raposa.","Use doesn't com um nome ou don't com We.","Use o verbo na forma base após a negação.","Termine com o detalhe da afirmação que você quer corrigir."]
]

var game
var preview := false
var done: Callable
var stage: Arena
var fox: Node3D
var guardian: Node3D
var turn := 0
var stability := MAX_STABILITY
var round_variant := 0
var finished := false
var animating := false
var attempts := 0
var hint_level := 0
var blocks: Array[String] = []
var tokens: Array[String] = []
var previous_errors: Array[String] = []
var motion: Tween
var prompt: Label
var feedback: Label
var status: Label
var progress: Label
var controls: Panel
var submit: Button
var hint: Button
var exit: Button
var slots: Array[Button] = []
var choices: Array[Button] = []

func build(bridge, round_index: int, callback: Callable) -> void:
	game = bridge
	done = callback
	round_variant = posmod(round_index,3)
	game.playing = false
	game.battle_ui.hide()
	build_arena()
	build_hud()
	open_turn()

func build_arena() -> void:
	stage = Arena.new()
	add_child(stage)

	var tint := ColorRect.new()
	tint.color = Color("#130e3d75")
	tint.size = Vector2(1280,720)
	tint.z_index = -95
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(tint)

	var moon := Node2D.new()
	moon.position = Vector2(913,180)
	stage.add_child(moon)
	moon.draw.connect(func():
		for radius in range(112,68,-4):
			moon.draw_circle(Vector2.ZERO,radius,Color("#ab6cf40b"),true,-1.0,true)
		moon.draw_circle(Vector2.ZERO,68,Color("#110d26"),true,-1.0,true)
		moon.draw_arc(Vector2.ZERO,68,0,TAU,96,Color("#eb9bc8"),3.0,true)
		moon.draw_arc(Vector2.ZERO,75,PI*0.85,TAU,80,Color("#d7a7cf69"),1.4,true)
	)

	var crystal := Polygon2D.new()
	crystal.position = stage.ground(Vector3(-7.05,0,0.45)) + Vector2(0,-26)
	crystal.z_index = 8
	crystal.color = SKY
	crystal.polygon = PackedVector2Array([Vector2(0,-22),Vector2(13,0),Vector2(0,19),Vector2(-13,0)])
	stage.add_child(crystal)
	var facet := Polygon2D.new()
	facet.color = Color("#eefaff")
	facet.polygon = PackedVector2Array([Vector2(0,-22),Vector2(3,2),Vector2(-13,0)])
	crystal.add_child(facet)

	fox = stage.creature(true)
	fox.position = FOX_POST
	fox.scale = Vector3.ONE * 1.65
	var sprite := fox.get_node("Art/Sprite") as Sprite2D
	sprite.modulate = VIOLET

func build_hud() -> void:
	var heading: Panel = game.panel(self,24,18,1232,96)
	heading.z_index = 100
	heading.add_theme_stylebox_override("panel",game.style(Color("#17152aee"),Color("#946080")))
	game.label(heading,"Posto de Vigia",20,5,410,30,17,VIOLET)
	game.label(heading,"Raposa do Eclipse",20,29,530,57,37,game.PAPER)
	progress = game.label(heading,"",541,15,440,32,22,GOLD)
	status = game.label(heading,"",541,52,440,29,19,SKY)
	exit = game.button(heading,"Sair do duelo",1010,21,202,52,leave)

	controls = game.panel(self,24,379,1232,322)
	controls.z_index = 100
	controls.add_theme_stylebox_override("panel",game.style(Color("#151729fc"),Color("#946080")))
	prompt = game.label(controls,"",22,12,1188,61,23,game.PAPER)
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback = game.label(controls,"",22,78,1188,50,19,SKY)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for index in range(4):
		var slot: Button = game.button(controls,"",22 + index * 300,137,286,45,remove_block.bind(index))
		slot.add_theme_font_size_override("font_size",21)
		slots.append(slot)
	for index in range(6):
		var choice: Button = game.button(controls,"",22 + index * 200,197,186,45,append_block.bind(index))
		choice.add_theme_font_size_override("font_size",20)
		choices.append(choice)
	hint = game.button(controls,"Dica",22,257,180,48,show_hint)
	submit = game.button(controls,"",908,257,302,48,confirm)

func exercise() -> Array:
	var variations: Array = EXERCISES[turn]
	return variations[round_variant]

func open_turn() -> void:
	animating = false
	attempts = 0
	hint_level = 0
	blocks.clear()
	previous_errors.clear()
	tokens.assign(exercise()[1] + exercise()[2])
	tokens.shuffle()
	# Do not present the answer in order even if the shuffle happens to reproduce it.
	if tokens.slice(0,4) == exercise()[1]:
		tokens.reverse()
	prompt.text = exercise()[0]
	feedback.text = "Monte a frase. Toque em um bloco montado para removê-lo. O primeiro erro de cada turno é gratuito."
	refresh()

func refresh() -> void:
	progress.text = "Turno %d de %d   ·   %s" % [turn+1,ACTIONS.size(),ACTIONS[turn]]
	progress.add_theme_color_override("font_color",ACTION_COLORS[turn])
	status.text = "Cristal   %d de %d" % [stability,MAX_STABILITY]
	for index in range(slots.size()):
		var selected := index < blocks.size()
		slots[index].text = "%s  ×" % blocks[index] if selected else "—"
		slots[index].disabled = animating or not selected
	for index in range(choices.size()):
		choices[index].text = tokens[index]
		choices[index].disabled = animating or blocks.size() == slots.size() or tokens[index] in blocks
	hint.disabled = animating
	submit.text = "Ativar %s" % ACTIONS[turn]
	submit.disabled = animating or blocks.size() != slots.size() or " ".join(blocks) in previous_errors

func append_block(index: int) -> void:
	if animating or finished or choices[index].disabled:
		return
	blocks.append(tokens[index])
	refresh()

func remove_block(index: int) -> void:
	if animating or finished or index >= blocks.size():
		return
	blocks.remove_at(index)
	refresh()

func model_sentence() -> String:
	return " ".join(exercise()[1]) + ("?" if turn == 1 else ".")

func first_error() -> int:
	var expected: Array = exercise()[1]
	for index in range(expected.size()):
		if index >= blocks.size() or blocks[index] != expected[index]:
			return index
	return 0

func show_hint() -> void:
	if animating or finished:
		return
	hint_level += 1
	if hint_level == 1:
		feedback.text = "Bloco %d. %s" % [first_error()+1,HINTS[turn][first_error()]]
	else:
		feedback.text = "Modelo para este turno · %s" % model_sentence()

func confirm() -> void:
	if animating or finished or submit.disabled:
		return
	var expected: Array = exercise()[1]
	var valid_slots: Array = []
	for word in expected:
		valid_slots.append([word])
	if not PhraseChallenge.accepts(blocks,valid_slots):
		handle_error()
		return
	animating = true
	feedback.text = "%s  %s" % [model_sentence(),SUCCESS[turn]]
	refresh()
	motion = create_tween()
	match turn:
		0:
			guardian = stage.creature(false)
			guardian.position = GUARD_POST
			var art := guardian.get_node("Art") as Node2D
			art.modulate.a = 0.0
			stage.burst(GUARD_POST,GOLD)
			motion.tween_property(art,"modulate:a",1.0,0.5)
		1:
			stage.burst(fox.position,MINT)
			motion.tween_property(fox,"position:x",FOX_POST.x+2.1,0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		2:
			stage.set_barrier(1.0,true)
			motion.tween_property(fox,"position:x",2.1,0.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			motion.tween_callback(func():
				stage.barrier_impact(0.45)
				stage.shield_impact(fox,1.0,true)
				stage.burst(fox.position,SKY)
			)
			var art := fox.get_node("Art") as Node2D
			motion.tween_property(art,"modulate:a",0.0,0.45)
	motion.tween_interval(0.35)
	motion.tween_callback(next_turn)

func handle_error() -> void:
	attempts += 1
	previous_errors.append(" ".join(blocks))
	var index := first_error()
	var correction := "Revise o bloco %d. %s" % [index+1,HINTS[turn][index]]
	if attempts == 1:
		feedback.text = "%s Outro erro tira um ponto do cristal. A dica é gratuita." % correction
		refresh()
		return
	stability -= 1
	feedback.text = "A raposa atingiu o cristal. %s" % correction
	animating = true
	refresh()
	var start := fox.position.x
	motion = create_tween()
	motion.tween_property(fox,"position:x",GUARD_POST.x+1.5,0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	motion.tween_callback(func(): stage.burst(Vector3(-7.05,0,0.45),VIOLET))
	motion.tween_property(fox,"position:x",start,0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.tween_callback(func():
		if stability == 0:
			show_result(false)
		else:
			animating = false
			refresh()
	)

func next_turn() -> void:
	if turn == ACTIONS.size()-1:
		show_result(true)
		return
	turn += 1
	open_turn()

func show_result(won: bool) -> void:
	finished = true
	controls.hide()
	var summary: Panel = game.panel(self,220,408,840,248)
	summary.z_index = 100
	game.label(summary,"Lembrança recuperada" if won else "O cristal se apagou",28,16,784,56,34,GOLD)
	var outcome := "A raposa guardou a lembrança. Na próxima tentativa, toque em Dica para revisar a frase antes de arriscar o cristal."
	if won:
		outcome = "O Guardião se lembrou da voz da Deusa das Palavras."
		if not preview:
			outcome += " O caminho para o Porto da Névoa está aberto."
	var detail: Label = game.label(summary,outcome,28,76,784,75,23,game.PAPER)
	detail.name = "Outcome"
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game.button(summary,"Continuar",28,174,230,54,close.bind(1 if won else 0))
	exit.hide()
	status.text = "Vitória" if won else "Derrota"

func leave() -> void:
	if finished:
		close(1 if stability > 0 else 0)
	else:
		close(-1)

func close(result: int) -> void:
	if not done.is_valid():
		return
	var callback := done
	done = Callable()
	if motion:
		motion.kill()
	remove_child(stage)
	stage.queue_free()
	hide()
	callback.call(result)
