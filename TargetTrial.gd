extends Node

const SUBJECT := "The guardian"
const VERB := "protects"
const TARGETS := ["the bridge.", "the crystal."]
const WALL_X := [0.25, -6.5]
const VOICES := [preload("res://audio/alvos/bridge.wav"), preload("res://audio/alvos/crystal.wav")]
var game
var controls: Panel
var fox: Node3D
var guardian: Node3D
var mission := 0
var guided := true
var chosen := -1
var running := false
var blocks: Array[String] = []
var tokens: Array = []
var markers: Array[Label] = []
var feedback: Label
var sentence: Label
var activate: Button
var options: Array[Button] = []

func begin(bridge) -> void:
	game = bridge
	fox = game.arena.creature(true)
	guardian = game.arena.creature(false)
	guardian.position = Vector3(-7.5,0.18,0)
	mission = randi_range(0,1)
	new_round()

func new_round() -> void:
	game.lesson_voice.stop()
	game.arena.set_barrier(0,false)
	if is_instance_valid(controls):
		controls.hide()
		controls.queue_free()
	blocks.clear()
	options.clear()
	chosen = -1
	running = false
	fox.position = Vector3(4.5 if mission == 0 else -1.8,0.18,0)
	controls = game.panel(game.hud,62,395,1156,308)
	markers.clear()
	for i in range(WALL_X.size()):
		var ground: Vector2 = game.arena.ground(Vector3(WALL_X[i],0,0))
		var marker: Panel = game.panel(controls,int(ground.x-controls.position.x)-102,-210,204,40)
		var caption: Label = game.label(marker,"PONTE" if i == 0 else "CRISTAL",0,0,204,40,18,game.PAPER)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		markers.append(caption)
	var task := "Segure a raposa no meio da ponte." if mission == 0 else "Ela passou do meio da ponte. Defenda o cristal."
	game.label(controls,task,22,10,895,42,25,game.PAPER)
	game.button(controls,"Voltar ao Pátio",933,12,200,44,leave)
	feedback = game.label(controls,"Monte a frase para escolher onde erguer a muralha.",22,60,844,36,19,game.SKY)
	if guided:
		game.button(controls,"Ouvir modelo",933,62,200,44,hear_model)
	sentence = game.label(controls,"",22,107,885,42,24,game.GOLD)
	tokens = [SUBJECT, VERB, TARGETS[0], TARGETS[1]]
	tokens.shuffle()
	for i in range(tokens.size()):
		options.append(game.button(controls,tokens[i],22+i*278,164,259,52,append_word.bind(tokens[i])))
	game.button(controls,"Desfazer",22,231,200,52,undo)
	activate = game.button(controls,"Erguer muralha",798,231,319,52,cast_wall)
	update_phrase()

func hear_model() -> void:
	game.lesson_voice.stream = VOICES[mission]
	game.lesson_voice.play()

func append_word(word: String) -> void:
	blocks.append(word)
	update_phrase()

func undo() -> void:
	if not blocks.is_empty():
		blocks.pop_back()
	update_phrase()

func update_phrase() -> void:
	sentence.text = " ".join(blocks) if not blocks.is_empty() else "_____   _____   _____"
	for b in options:
		b.disabled = blocks.size() >= 3 or b.text in blocks
	activate.disabled = blocks.size() != 3

func cast_wall() -> void:
	if blocks.size() != 3:
		return
	if blocks[0] != SUBJECT or blocks[1] != VERB or blocks[2] not in TARGETS:
		feedback.text = "Confira a ordem: quem protege, a ação e o alvo."
		return
	chosen = TARGETS.find(blocks[2])
	game.lesson_voice.stop()
	game.arena.set_barrier(WALL_X[chosen],true)
	markers[chosen].text += " · BARREIRA"
	markers[chosen].add_theme_color_override("font_color",game.MINT)
	for child in controls.get_children():
		if child is Button and child.text != "Voltar ao Pátio":
			child.hide()
	feedback.text = "Observe onde a raposa para."
	running = true

func _physics_process(dt: float) -> void:
	if not running:
		return
	var stop_x: float = WALL_X[chosen] + game.BARRIER_STOP_X - game.BARRIER_X
	var next_x := fox.position.x - 2.7 * dt
	if fox.position.x >= stop_x and next_x <= stop_x:
		fox.position.x = stop_x
		game.arena.barrier_impact(fox.position.z)
		finish_round()
	else:
		fox.position.x = maxf(-8.0,next_x)
		if fox.position.x <= -8.0:
			finish_round()

func finish_round() -> void:
	running = false
	if chosen == mission:
		feedback.text = "A raposa parou no meio da ponte." if mission == 0 else "A muralha segurou a raposa diante do cristal."
	else:
		feedback.text = "O cristal ficou protegido, mas a raposa atravessou o meio." if mission == 0 else "A muralha ficou atrás da raposa. Ela alcançou o cristal."
	game.button(controls,"Repetir situação",22,231,260,52,new_round)
	game.button(controls,"Próximo desafio",798,231,319,52,next_challenge)

func next_challenge() -> void:
	guided = false
	mission = 1 - mission
	new_round()

func leave() -> void:
	running = false
	game.lesson_voice.stop()
	game.arena.set_barrier(0,false)
	fox.queue_free()
	guardian.queue_free()
	controls.hide()
	controls.queue_free()
	game.lesson_panel.show()
	queue_free()
