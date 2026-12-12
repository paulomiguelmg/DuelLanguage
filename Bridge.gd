extends Node3D

const PhraseChallenge = preload("res://PhraseChallenge.gd")
const JourneyMap = preload("res://JourneyMap.gd")
const EclipseBoss = preload("res://EclipseBoss.gd")
const WorldEnglish = preload("res://WorldEnglish.gd")
const Stage = preload("res://Arena.gd")

const PAPER := Color("#f6ecd6")
const MINT := Color("#74e0c7")
const GOLD := Color("#e6b873")
const DARK := Color("#17233a")
const MUTED := Color("#a9bbd1")
const SKY := Color("#9bd2ff")
const BARRIER := 6
const BARRIER_WORDS := ["The guardian", "can", "block the foxes."]
const BARRIER_VOICE := preload("res://audio/licao_can/barreira.wav")
const BARRIER_X := 0.25
const BARRIER_STOP_X := BARRIER_X+1.125
const BARRIER_DURATION := 4.0
const BARRIER_RECHARGE := 12.0
const GUARD_POST := Vector3(-6.7, 0.18, 0)
const GUARDIAN_SPEED := 4.9
const REPEL := 5
const REPEL_WORDS := ["The guardian", "can", "push the foxes back."]
enum RepelCharge { EMPTY, READY, SPENT }

var phrase_rematch := false
var routine_index := 0
var request_index := 0
var negative_index := 0
var repel_charge := RepelCharge.EMPTY
var varied_exercise: Dictionary = {}
var varied_attempts := 0
var lesson_card := BARRIER
var drill_guardian: Node3D
var drill_controls: Panel
var drill_foxes: Array[Node3D] = []
var incoming := Node2D.new()
var campaign_battle := false
var river_step := -1
var river_charge := RepelCharge.EMPTY
var journey_river_won := false
var journey_practiced := false
var journey_rematch_won := false
var boss_won := false
var boss_round := 0
var preview_round := 0
var world_wins: Array[bool] = [false,false,false]
var world_rounds: Array[int] = [0,0,0]
var world := 0
var awaiting_power := false
var location_label: Label
const WORLD_CARDS := [0,0,2,BARRIER]
const WORLD_GRAMMAR := ["","Passado simples","Present perfect","Past perfect"]
const WORLD_OUTCOMES := [
	"",
	"A barqueira encontrou o cais. Uma página molhada aponta para o Arquivo dos Ecos.",
	"A arquivista decifrou a página. A voz da Deusa ecoa atrás do Portão do Santuário.",
	"O relato verdadeiro rompeu o selo. A Deusa sussurra seu nome. Fim deste capítulo."
]
var save_path := "user://duel.cfg"
# name, English verb, English target, local effect
const CARDS := [
	["Invocação", "Summon", "the guardian", "Traz o Guardião para a ponte."],
	["Proteção", "Guard", "the crystal", "Recua para defender o cristal."],
	["Perseguição", "Chase", "the lead fox", "Persegue a raposa mais avançada."],
	["Resistência", "Defend", "the bridge", "Segura a passagem no centro."],
	["Restauração", "Repair", "the crystal", "Restaura 2 de integridade."],
	["Repulsão", "Push", "the foxes back", "Empurra todas as raposas para trás."]
]
const LIMITS := [2,4,6]
const REMATCH_LIMIT := 4
const REMATCH_WARNING_TIME := 3.8
const REMATCH_GROUP_INTERVAL := 0.22
const REMATCH_GROUP_SPEED := 3.2
var arena := Stage.new()
var hud := Control.new()
var deck: Array[Button] = []
var banner: Label
var health: Label
var wave_label: Label
var sheet: Control
var composer: Panel
var tempo: Button
var lesson_panel: Panel
var lesson_voice := AudioStreamPlayer.new()
var battle_ui := Control.new()
var bridge_wave := 0
var barrier_time := 0.0
var barrier_cooldown := 0.0
var phrase_blocks: Array[String] = []
var phrase_choices: Array[String] = []
var card := -1
var verb_ok := false
var slow := true
var unlocked := false
var playing := false
var wave := 0
var spawned := 0
var integrity := 6
var kills := 0
var spawn_time := 0.0
var guardian_velocity := Vector3.ZERO
var stride := 0.0
var facing := 1.0
const SHIELD_RANGE := 1.35
const SHIELD_WINDUP := 0.12
const SHIELD_INTERVAL := 0.66
const HIT_PUSH_SPEED := 9.0
const HIT_PUSH_DECELERATION := 50.0
var attack_target: Node3D
var attack_time := 0.0
var cooldowns := [0.0,0.0,0.0,0.0,0.0,0.0]
var stance := 3
var hero: Node3D
var foes: Array[Node3D] = []
var anim := 0.0
var sound := AudioStreamPlayer.new()
var tones := {}

func _ready() -> void:
	add_child(arena)
	arena.add_child(incoming)
	incoming.position = arena.ground(Vector3(8.2,0,-1.5))
	incoming.z_index = 35
	for i in range(3):
		var silhouette := Sprite2D.new()
		silhouette.texture = Stage.ACTORS
		silhouette.hframes = 3
		silhouette.vframes = 2
		silhouette.frame = 3
		silhouette.scale = Vector2.ONE*0.12
		silhouette.position = Vector2(i*25-22,-36-i%2*7)
		silhouette.modulate = Color("#b997e7b8")
		incoming.add_child(silhouette)
	incoming.hide()
	add_child(sound)
	add_child(lesson_voice)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var save := ConfigFile.new()
	if save.load(save_path) == OK:
		unlocked = save.get_value("collection","repel",false)
		journey_practiced = save.get_value("journey","patio",false)
		journey_rematch_won = save.get_value("journey","phrase_rematch",false)
		journey_river_won = save.get_value("journey","river",false)
		boss_won = save.get_value("journey","eclipse",false)
		boss_round = maxi(0,int(save.get_value("journey","eclipse_round",0)))
		for index in range(world_wins.size()):
			var key: String = JourneyMap.WORLDS[index+1][0]
			world_wins[index] = save.get_value("worlds",key,false)
			world_rounds[index] = maxi(0,int(save.get_value("rounds",key,0)))
		routine_index = maxi(0,int(save.get_value("journey","routine_index",0)))
		request_index = maxi(0,int(save.get_value("journey","request_index",0)))
		negative_index = maxi(0,int(save.get_value("journey","negative_index",0)))
	build_hud()
	show_journey_map()

func style(bg: Color, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	return s

func place(parent: Control, n: Control, x: float,y: float,w: float,h: float) -> void:
	parent.add_child(n)
	n.position = Vector2(x,y)
	n.size = Vector2(w,h)

func panel(parent: Control,x: int,y: int,w: int,h: int) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel",style(Color("#171b22f4"),Color("#b58a48")))
	place(parent,p,x,y,w,h)
	return p

func label(parent: Control,words: String,x: int,y: int,w: int,h: int,px: int,c: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",c)
	place(parent,l,x,y,w,h)
	l.text = words
	return l

func button(parent: Control,words: String,x: int,y: int,w: int,h: int,action: Callable) -> Button:
	var b := Button.new()
	b.text = words
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",style(DARK,Color("#60778a")))
	b.add_theme_stylebox_override("hover",style(Color("#285052"),MINT))
	b.add_theme_stylebox_override("pressed",style(Color("#305e62"),GOLD))
	b.add_theme_stylebox_override("disabled",style(Color("#202c40"),Color("#39485a")))
	if action.is_valid():
		b.pressed.connect(action)
	place(parent,b,x,y,w,h)
	return b

func picture(parent: Control, index: int, x: int, y: int, w: int, h: int) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = preload("res://art/cartas.png")
	atlas.region = Rect2((index%3)*512, floori(index/3.0)*512,512,512)
	var pic := TextureRect.new()
	pic.texture = atlas
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent,pic,x,y,w,h)
	return pic

func build_hud() -> void:
	place(hud,battle_ui,0,0,1280,720)
	battle_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := panel(battle_ui,18,15,238,66)
	location_label = label(top,"A PONTE DE TINTA",14,4,213,27,17,GOLD)
	health = label(top,"",14,29,215,29,19,MINT)
	var chapter := panel(battle_ui,1028,15,233,66)
	wave_label = label(chapter,"",15,4,203,25,17,GOLD)
	tempo = button(chapter,"Frases: câmera lenta",10,31,213,29,toggle_tempo)
	var hint := panel(battle_ui,173,485,934,31)
	banner = label(hint,"",10,0,914,31,15,PAPER)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in range(CARDS.size()+1):
		var is_barrier := i == BARRIER
		var b := button(battle_ui,"",66+i*166,529,152,179,select_card.bind(i))
		var accent := SKY if is_barrier else GOLD
		var background := Color("#183450") if is_barrier else Color("#241c22")
		var border := style(background,accent.darkened(0.25))
		border.set_border_width_all(3)
		b.add_theme_stylebox_override("normal",border)
		b.add_theme_stylebox_override("disabled",border)
		var pic := picture(b,3 if is_barrier else i,6,6,140,121)
		pic.name = "Illustration"
		var name_text := "Barreira de Tinta" if is_barrier else str(CARDS[i][0])
		var title := label(b,name_text,2,127,148,26,18,accent)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var caption := label(b,"",2,151,148,19,13,PAPER)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.name = "Caption"
		b.pivot_offset = Vector2(76,178)
		b.mouse_entered.connect(lift_card.bind(b,true))
		b.mouse_exited.connect(lift_card.bind(b,false))
		b.tooltip_text = "Detém as raposas no meio da ponte por até quatro segundos." if is_barrier else CARDS[i][3]
		deck.append(b)
	refresh()

func lift_card(b: Button, raised: bool) -> void:
	var rise := raised and not b.disabled
	if b.has_meta("hover_tween"):
		var previous: Tween = b.get_meta("hover_tween")
		previous.kill()
	var motion := create_tween().set_parallel()
	b.set_meta("hover_tween",motion)
	motion.tween_property(b,"position:y",519 if rise else 529,0.13)
	motion.tween_property(b,"scale",Vector2.ONE*(1.035 if rise else 1.0),0.13)

func toggle_tempo() -> void:
	slow = not slow
	tempo.text = "Frases: câmera lenta" if slow else "Frases: tempo real"

func refresh() -> void:
	location_label.text = "A PONTE DE TINTA" if world == 0 else JourneyMap.WORLDS[world][1]
	wave_label.text = "REVANCHE · 1 ONDA" if phrase_rematch else "ONDA   %d / 3" % (wave+1)
	if river_step == 2:
		wave_label.text = "MARGEM · 1 ONDA"
	health.text = "CRISTAL   %d / 6" % integrity
	var barrier_card := deck[BARRIER]
	barrier_card.disabled = not can_cast_barrier()
	var barrier_caption := "Afirmação · Can"
	if playing and not is_instance_valid(hero):
		barrier_caption = "Invoque primeiro"
	elif barrier_time > 0.0:
		barrier_caption = "Ativa · %ds" % ceili(barrier_time)
	elif barrier_cooldown > 0.0:
		barrier_caption = "Recarga %ds" % ceili(barrier_cooldown)
	barrier_card.get_node("Caption").text = barrier_caption
	barrier_card.get_node("Illustration").modulate = Color("#6b8cb2") if barrier_card.disabled else SKY
	for i in range(CARDS.size()):
		var locked: bool = i == 5 and not unlocked
		var extra := str(CARDS[i][1])
		if locked:
			extra = "Vença a fase"
		elif cooldowns[i] > 0:
			extra = "Recarga %ds" % ceili(cooldowns[i])
		deck[i].get_node("Caption").text = extra
		deck[i].disabled = not playing or lesson_panel != null or locked or cooldowns[i]>0 or (i==0 and hero!=null) or (i!=0 and hero==null)
		deck[i].get_node("Illustration").modulate = Color("#72717d") if locked else Color.WHITE
	if uses_varied_phrases():
		for i in range(deck.size()):
			if not deck[i].disabled:
				deck[i].get_node("Caption").text = "Pedido com can" if i == REPEL else "Afirmação"
	if phrase_rematch:
		deck[REPEL].get_node("Caption").text = ["Pedido com can","Pronta · toque","Carga usada"][repel_charge]
		if repel_charge == RepelCharge.SPENT or (repel_charge == RepelCharge.READY and foes.is_empty()):
			deck[REPEL].disabled = true
	if river_step == 2:
		barrier_card.get_node("Caption").text = ["Negação","Pronta · toque","Carga usada"][river_charge]
		barrier_card.disabled = river_charge == RepelCharge.SPENT or (river_charge == RepelCharge.READY and foes.is_empty())

	if world > 0 and playing:
		wave_label.text = JourneyMap.WORLDS[world][0]+"   ·   1 ONDA"
		for i in range(deck.size()):
			if awaiting_power and i != WORLD_CARDS[world]:
				deck[i].disabled = true
			if not deck[i].disabled:
				deck[i].get_node("Caption").text = WORLD_GRAMMAR[world]
			elif awaiting_power:
				deck[i].get_node("Caption").text = "Aguarde"
		if world == 3 and river_charge != RepelCharge.EMPTY:
			barrier_card.disabled = river_charge == RepelCharge.SPENT or foes.is_empty()
			barrier_card.get_node("Caption").text = "Pronta · toque" if river_charge == RepelCharge.READY else "Carga usada"

func uses_varied_phrases() -> bool:
	return world > 0 or campaign_battle or phrase_rematch or river_step == 2

func show_sheet(title: String,story: String,cta: String,action: Callable) -> void:
	sheet = panel(hud,262,153,756,278)
	picture(sheet,5 if unlocked and not playing and wave==2 else 0,7,7,211,264)
	label(sheet,"DUELLANGUAGE   /   CAMPANHA",238,18,490,24,15,MINT)
	label(sheet,title,238,50,495,52,32,GOLD)
	var desc := label(sheet,story,238,102,490,94,18,PAPER)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(sheet,cta,238,209,199,47,action)
	button(sheet,"Treinar",445,209,124,47,func():
		intro()
		show_can_lesson()
	)
	button(sheet,"Santuário",577,209,154,47,intro)
	button(sheet,"Mapa",590,13,141,40,show_journey_map)

func clear_stage() -> void:
	world = 0
	awaiting_power = false
	arena.modulate_landscape(Color.WHITE)
	river_step = -1
	phrase_rematch = false
	campaign_battle = false
	if is_instance_valid(sheet):
		sheet.hide()
		sheet.queue_free()
	for f in foes:
		f.queue_free()
	foes.clear()
	if is_instance_valid(hero):
		hero.queue_free()
		hero = null
	battle_ui.hide()

func intro() -> void:
	clear_stage()
	sheet = Panel.new()
	sheet.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	place(hud,sheet,0,0,1280,720)
	var shade := GradientTexture2D.new()
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("#17162733"),Color("#101827f9")])
	shade.fill_from = Vector2(0.27,0.5)
	shade.fill_to = Vector2(0.66,0.5)
	var veil := TextureRect.new()
	veil.texture = shade
	place(sheet,veil,0,0,1280,720)
	var crystal_shade := GradientTexture2D.new()
	crystal_shade.fill = GradientTexture2D.FILL_RADIAL
	crystal_shade.fill_from = Vector2(0.5,0.5)
	crystal_shade.fill_to = Vector2(1.0,0.5)
	crystal_shade.gradient = Gradient.new()
	crystal_shade.gradient.colors = PackedColorArray([Color("#11162be8"),Color("#11162b00")])
	var dormant := TextureRect.new()
	dormant.texture = crystal_shade
	place(sheet,dormant,120,84,138,145)
	var portrait := AtlasTexture.new()
	portrait.atlas = Stage.ACTORS
	portrait.region = Rect2(0,0,512,512)
	var guard := TextureRect.new()
	guard.texture = portrait
	guard.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	place(sheet,guard,164,108,284,284)
	label(sheet,"DUELLANGUAGE",714,150,515,36,22,MINT)
	label(sheet,"Modos de\njogo",710,195,550,150,59,PAPER)
	label(sheet,"Proteja o último cristal da Deusa.",714,357,516,42,22,GOLD)
	var duel := button(sheet,"Duelar",714,437,236,65,start)
	duel.add_theme_stylebox_override("normal",style(Color("#6c482b"),GOLD))
	button(sheet,"Treinar",968,437,236,65,show_can_lesson)
	var trial_button := button(sheet,"Desafio da Barreira: ponte ou cristal?",714,526,490,66,func():
		show_can_lesson()
		open_target_trial()
	)
	trial_button.add_theme_stylebox_override("normal",style(Color("#214846"),MINT))
	button(sheet,"Mapa da jornada",714,608,236 if unlocked else 490,58,show_journey_map)
	if unlocked:
		button(sheet,"Revanche de frases · 1 onda",968,608,236,58,start_phrase_rematch)

func show_journey_map(notice := "", selected := -1) -> void:
	clear_stage()
	var journey := JourneyMap.new()
	sheet = journey
	place(hud,journey,34,48,1212,624)
	journey.build(self,notice,selected)

func open_boss(preview := false) -> void:
	if not preview and not journey_river_won:
		return
	clear_stage()
	var encounter := EclipseBoss.new()
	encounter.preview = preview
	sheet = encounter
	place(hud,encounter,0,0,1280,720)
	encounter.build(self,preview_round if preview else boss_round,finish_boss.bind(preview))

func finish_boss(result: int, preview: bool) -> void:
	var notice := ""
	if result >= 0:
		if preview:
			preview_round += 1
			notice = ("Vitória" if result == 1 else "Derrota")+" no teste. O progresso da jornada foi mantido."
		else:
			boss_round += 1
			if result == 1:
				boss_won = true
			notice = "A lembrança revela o caminho até o Porto da Névoa." if result == 1 else "O cristal se apagou. Tente o Posto de Vigia outra vez."
			if not save_profile():
				notice += " Progresso salvo apenas nesta sessão."
	show_journey_map(notice,4 if not preview and result != 1 else -1)

func open_world(level: int) -> void:
	if level < 1 or level > 3 or not boss_won or (level > 1 and not world_wins[level-2]):
		return
	world = level
	sheet.hide()
	var region: Array = JourneyMap.WORLDS[level]
	arena.modulate_landscape(Color.WHITE.lerp(region[2],0.42))
	var intro_item := WorldEnglish.exercise(level,true,0)
	show_story(region[0]+"   /   "+region[1]+"     •     A lembrança",intro_item.story)
	open_varied_composer(WORLD_CARDS[level])

func enter_world_battle() -> void:
	start()
	awaiting_power = true
	if world != 1:
		resolve_card(0)
	banner.text = [
		"",
		"Relate outra pista na carta Invocação. O Guardião voltará para defender a travessia.",
		"Toque em Perseguição. Outra experiência ajudará o Guardião a seguir o rastro.",
		"Toque em Barreira de Tinta. Reconstrua a sequência para preparar a defesa."
	][world]
	refresh()

func finish_world(won: bool) -> void:
	if won:
		world_wins[world-1] = true
	var notice: String = WORLD_OUTCOMES[world] if won else "Cristal perdido. Retome a pista e tente outra vez."
	if not save_profile():
		notice += " Progresso salvo apenas nesta sessão."
	show_journey_map(notice,-1 if won else 4+world)

func open_journey_practice() -> void:
	sheet.hide()
	show_story("A1   /   PÁTIO DO GUARDIÃO       •       Tutorial","O mago apagou seu nome. O Guardião ainda pode reconhecer você por uma lembrança da escola.")
	composer = panel(hud,166,398,948,254)
	var invitation := button(composer,"",18,17,216,216,open_phrase_practice)
	picture(invitation,0,2,2,212,212)
	label(composer,"1 de 2   ·   Acorde o Guardião",262,18,660,44,29,GOLD)
	label(composer,"Toque em Invocação e conte um hábito em inglês. Para corrigir a frase, toque no bloco que quer retirar.",262,66,650,95,21,PAPER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(composer,"Mapa",262,175,155,54,return_from_journey_practice)
	button(composer,"Invocação",455,175,455,54,open_phrase_practice).add_theme_stylebox_override("normal",style(Color("#21514c"),MINT))

func show_story(title: String, story: String) -> void:
	if is_instance_valid(lesson_panel):
		lesson_panel.hide()
		lesson_panel.queue_free()
	lesson_panel = panel(hud,138,24,1004,136)
	label(lesson_panel,title,24,10,938,34,21,GOLD)
	label(lesson_panel,story,24,49,938,74,22,PAPER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func prepare_tutorial_request() -> void:
	show_story("A1   /   PÁTIO DO GUARDIÃO       •       2 de 2","A fumaça do mago invadiu a sala de aula. Peça ao Guardião que abra uma saída. O vento vai afastar a raposa.")
	var fox := arena.creature(true)
	fox.position = Vector3(1.8,0.18,0)
	foes.append(fox)
	open_varied_composer(REPEL)

func show_tutorial_effect(chosen: int, sentence: String) -> void:
	close_composer()
	lesson_panel.hide()
	var summon := chosen == 0
	if summon:
		resolve_card(0)
	else:
		for fox in foes:
			arena.burst(fox.position,Stage.GOLD)
			fox.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(fox,"position:x",7.0,0.55)
		tone(605)
		journey_practiced = true
	composer = panel(hud,175,413,930,239)
	label(composer,sentence,24,14,880,43,27,MINT)
	var result := "O Guardião reconheceu você e voltou à ponte. Agora faça um pedido de ajuda." if summon else "A corrente de ar afastou a raposa! Na Ponte, invoque o Guardião e proteja o cristal. A vitória libera Repulsão no seu baralho."
	if not summon and not save_profile():
		result += " Progresso salvo só nesta sessão."
	label(composer,result,24,65,880,98,20,PAPER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if summon:
		button(composer,"Voltar ao mapa",24,169,245,50,return_from_journey_practice)
		button(composer,"Praticar pergunta",570,169,332,50,prepare_tutorial_request)
	else:
		button(composer,"Continuar jornada",570,169,332,50,return_from_journey_practice)

func start_journey_battle(varied: bool) -> void:
	if varied:
		start_phrase_rematch()
	else:
		start()
	campaign_battle = playing
	refresh()

func return_from_journey_practice() -> void:
	close_composer()
	close_lesson()

func open_river_lesson() -> void:
	if not journey_rematch_won:
		return
	river_step = 0
	sheet.hide()
	show_story("A1   /   MARGEM DO RIO       •       Desfaça a mentira","O mago trocou as rotas no diário de Lia. Corrija as pistas falsas sobre a viagem para restaurar a Barreira.")
	open_varied_composer(BARRIER)

func advance_river_lesson() -> void:
	river_step += 1
	if river_step == 1:
		open_varied_composer(BARRIER)
		return
	start()
	river_step = 2
	resolve_card(0)
	banner.text = "Complete a ficha para preparar a Barreira e começar a onda."
	open_varied_composer(BARRIER)

func save_profile() -> bool:
	var save := ConfigFile.new()
	var loaded := save.load(save_path)
	if loaded != OK and loaded != ERR_FILE_NOT_FOUND:
		return false
	save.set_value("collection","repel",unlocked)
	save.set_value("journey","patio",journey_practiced)
	save.set_value("journey","phrase_rematch",journey_rematch_won)
	save.set_value("journey","river",journey_river_won)
	save.set_value("journey","eclipse",boss_won)
	save.set_value("journey","eclipse_round",boss_round)
	for index in range(world_wins.size()):
		var key: String = JourneyMap.WORLDS[index+1][0]
		save.set_value("worlds",key,world_wins[index])
		save.set_value("rounds",key,world_rounds[index])
	save.set_value("journey","routine_index",routine_index)
	save.set_value("journey","request_index",request_index)
	save.set_value("journey","negative_index",negative_index)
	return save.save(save_path) == OK

func start_phrase_rematch() -> void:
	if not unlocked:
		return
	start(true)

func start(varied := false) -> void:
	river_step = -1
	river_charge = RepelCharge.EMPTY
	campaign_battle = false
	phrase_rematch = varied
	repel_charge = RepelCharge.EMPTY
	incoming.hide()
	if is_instance_valid(sheet):
		sheet.hide()
		sheet.queue_free()
		sheet = null
	close_lesson()
	close_composer()
	for f in foes:
		f.queue_free()
	foes.clear()
	if is_instance_valid(hero):
		hero.queue_free()
	hero = null
	wave = 0
	spawned = 0
	kills = 0
	integrity = 6
	bridge_wave = randi_range(0, LIMITS.size()-1)
	reset_barrier()
	barrier_cooldown = 0.0
	spawn_time = 1.6 if varied else 0.8
	attack_time = 0
	attack_target = null
	guardian_velocity = Vector3.ZERO
	stride = 0.0
	facing = 1.0
	stance = 3
	cooldowns.fill(0.0)
	playing = true
	battle_ui.show()
	banner.text = "Invoque o Guardião para começar. Escolha a carta Invocação."
	refresh()

func show_can_lesson(chosen := BARRIER) -> void:
	if playing or (chosen == REPEL and not unlocked):
		return
	close_lesson()
	lesson_card = chosen
	sheet.hide()
	lesson_panel = panel(hud,64,66,1152,588)
	label(lesson_panel,"Pátio do Guardião",34,20,740,58,38,GOLD)
	button(lesson_panel,"Santuário",902,25,212,50,close_lesson)
	var repel := chosen == REPEL
	picture(lesson_panel,5 if repel else 3,38,103,310,310)
	var barrier := button(lesson_panel,"Barreira de Tinta",38,434,310,53,show_can_lesson.bind(BARRIER))
	var repulsion := button(lesson_panel,"Repulsão",38,498,310,53,show_can_lesson.bind(REPEL))
	barrier.disabled = not repel
	repulsion.disabled = repel or not unlocked
	if not unlocked:
		repulsion.text = "Repulsão · bloqueada"
		var locked_art := picture(repulsion,5,6,6,41,41)
		locked_art.modulate = Color("#555360")
	label(lesson_panel,"Expressar capacidade com can",384,107,730,45,29,SKY)
	var task := "As raposas passaram da muralha. Faça-as recuar." if repel else "Pare as raposas antes que atravessem a ponte."
	label(lesson_panel,task,384,169,730,74,23,PAPER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var words := REPEL_WORDS if repel else BARRIER_WORDS
	button(lesson_panel,"▶  "+" ".join(words),384,259,725,58,play_lesson_audio)
	label(lesson_panel,"O Guardião consegue empurrar as raposas para trás." if repel else "O Guardião consegue bloquear as raposas.",384,329,725,38,19,PAPER)
	label(lesson_panel,"Para expressar capacidade, use sujeito + can + verbo na forma base.",384,374,725,60,19,MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(lesson_panel,"Praticar a carta",384,444,306,55,open_barrier_composer.bind(chosen))
	if not repel:
		button(lesson_panel,"Teste: dois alvos",716,444,393,55,open_target_trial)
	if not unlocked:
		label(lesson_panel,"Vença para conquistar Repulsão.",384,513,325,40,17,GOLD)

	button(lesson_panel,"Ativar cartas com frases",716,507,393,52,open_phrase_practice)

func open_phrase_practice() -> void:
	open_varied_composer(0)

func open_varied_composer(chosen: int) -> void:
	close_composer()
	if lesson_panel != null:
		lesson_voice.stop()
		lesson_panel.visible = sheet is JourneyMap
	card = chosen
	if world > 0:
		varied_exercise = WorldEnglish.exercise(world,lesson_panel != null,world_rounds[world-1])
	elif chosen == BARRIER and river_step >= 0:
		varied_exercise = PhraseChallenge.river_exercise(river_step,negative_index)
	else:
		varied_exercise = PhraseChallenge.exercise(REPEL if chosen == REPEL else 0,lesson_panel != null,request_index if chosen == REPEL else routine_index)
	varied_attempts = 0
	phrase_choices.clear()
	for slot in varied_exercise.slots:
		phrase_choices.append_array(slot)
	if varied_exercise.has("distractor"):
		phrase_choices.append(varied_exercise.distractor)
	phrase_choices.shuffle()
	draw_varied_composer()

func draw_varied_composer(feedback := "") -> void:
	if is_instance_valid(composer):
		composer.hide()
		composer.queue_free()
	var practice := lesson_panel != null
	var width := 1176 if world > 0 else 944
	composer = panel(hud,640-width*0.5,390 if practice else 8,width,316 if practice else 234)
	var repel := card == REPEL
	var name_text := "Barreira de Tinta" if card == BARRIER else str(CARDS[card][0])
	var heading := name_text+(" · Pedido com can" if repel else " · Conte sua rotina")
	if varied_exercise.get("negative_agreement",false):
		heading = "Margem do Rio · Negação"
	if world > 0:
		heading = name_text+"   ·   "+WORLD_GRAMMAR[world]
	label(composer,heading,18,5,width-160,33,22,SKY)
	if practice and sheet is JourneyMap:
		button(composer,"Mapa",width-129,6,111,39,return_from_journey_practice)
	else:
		button(composer,"Voltar",width-129,6,111,39,close_composer)
	label(composer,varied_exercise.prompt,18,40,width-36,34,19,PAPER)
	var count: int = varied_exercise.slots.size()
	var slot_width := floori(float(width-36)/count)
	var choice_width := floori(float(width-36)/phrase_choices.size())
	for index in range(count):
		var picked := index < phrase_blocks.size()
		var text := phrase_blocks[index] if picked else "_____"
		if picked and index == count-1:
			text += str(varied_exercise.punctuation)
		if picked:
			text += "  ×"
		var block := button(composer,text,18+index*slot_width,78,slot_width-8,44,remove_varied_block.bind(index))
		block.disabled = not picked
	for index in range(phrase_choices.size()):
		var word := phrase_choices[index]
		var option := button(composer,word,18+index*choice_width,130,choice_width-8,47,add_varied_block.bind(word))
		option.add_theme_font_size_override("font_size",15 if word.length() > 16 else 17)
		option.disabled = word in phrase_blocks or phrase_blocks.size() == count
	var submit_text := "Preparar Repulsão" if repel and (practice or phrase_rematch) else "Confirmar frase"
	if practice and sheet is JourneyMap and repel:
		submit_text = "Usar Repulsão"
	var confirm := button(composer,submit_text,width-221,183,202,43,submit_varied_phrase)
	confirm.disabled = phrase_blocks.size() != count
	label(composer,feedback,18,181,width-254,44,16,MINT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if practice:
		label(composer,"Exemplo   ·   "+str(varied_exercise.model),18,233,790,35,18,PAPER)
		if world > 0:
			label(composer,varied_exercise.rule,18,269,width-36,31,18,MUTED)
		elif river_step >= 0:
			var rule := "Com we, use don’t e o verbo na forma base." if river_step == 0 else "Com she, use doesn’t. O verbo continua walk."
			label(composer,rule,18,269,790,31,17,MUTED)
		elif sheet is JourneyMap:
			var guide := "Para pedir ajuda, comece com Can you e acrescente a ação." if repel else "Comece com I (eu) ou We (nós). Depois, diga o que faz e quando."
			label(composer,guide,18,269,790,31,17,MUTED)

func add_varied_block(word: String) -> void:
	phrase_blocks.append(word)
	draw_varied_composer()

func remove_varied_block(index: int) -> void:
	phrase_blocks.remove_at(index)
	draw_varied_composer()

func submit_varied_phrase() -> void:
	if not PhraseChallenge.accepts_exercise(phrase_blocks,varied_exercise):
		varied_attempts += 1
		draw_varied_composer(PhraseChallenge.feedback(phrase_blocks,varied_exercise,varied_attempts))
		return
	var chosen := card
	var sentence := " ".join(phrase_blocks)+str(varied_exercise.punctuation)
	if world > 0:
		if lesson_panel != null:
			close_composer()
			composer = panel(hud,166,407,948,248)
			label(composer,sentence,24,20,900,44,25,MINT)
			label(composer,"A primeira lembrança voltou. Agora use outra pista sem o exemplo. As raposas só vão avançar quando você acertar.",24,76,896,83,21,PAPER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			button(composer,"Mapa",24,174,186,52,return_from_journey_practice)
			button(composer,"Entrar na arena",610,174,310,52,enter_world_battle)
			return
		close_composer()
		world_rounds[world-1] += 1
		awaiting_power = false
		if chosen == BARRIER and world == 3:
			river_charge = RepelCharge.READY
			banner.text = "Sequência recuperada. Toque na Barreira quando o grupo se aproximar do centro."
		elif chosen == BARRIER:
			raise_barrier()
			banner.text = "Barreira de Tinta ativa."
		else:
			resolve_card(chosen)
			banner.text = sentence+"  •  "+str(CARDS[chosen][3])
		refresh()
		return
	if chosen == BARRIER and river_step >= 0:
		close_composer()
		if river_step < 2:
			lesson_panel.hide()
			composer = panel(hud,218,447,844,188)
			label(composer,sentence,20,13,800,45,26,MINT)
			label(composer,"Frase correta.",20,66,790,40,19,PAPER)
			button(composer,"Voltar ao mapa",20,123,250,46,return_from_journey_practice)
			button(composer,"Próxima ficha" if river_step == 0 else "Entrar na arena",554,123,270,46,advance_river_lesson)
		else:
			negative_index += 1
			river_charge = RepelCharge.READY
			banner.text = "Barreira pronta. Toque na carta quando as raposas chegarem."
			refresh()
		return
	if lesson_panel != null:
		if sheet is JourneyMap:
			show_tutorial_effect(chosen,sentence)
			return
		close_composer()
		lesson_panel.hide()
		composer = panel(hud,218,447,844,188)
		label(composer,sentence,20,13,800,45,26,MINT)
		label(composer,"Frase correta. Esta estrutura ativa a carta.",20,66,790,40,19,PAPER)
		button(composer,"Voltar ao Pátio",20,123,250,46,close_composer)
		if chosen == 0:
			button(composer,"Praticar pergunta",554,123,270,46,open_varied_composer.bind(REPEL))
		return
	close_composer()
	if chosen == REPEL:
		request_index += 1
	else:
		routine_index += 1
	if chosen == REPEL and phrase_rematch:
		repel_charge = RepelCharge.READY
		banner.text = sentence+"  •  Toque em Repulsão quando quiser usá-la."
		refresh()
	elif chosen == BARRIER:
		raise_barrier()
		banner.text = sentence+"  •  Barreira de Tinta ativa."
	else:
		resolve_card(chosen)
		var effect := str(CARDS[chosen][3])
		if chosen == 0 and phrase_rematch:
			effect = "Guardião invocado. Prepare Repulsão."
		banner.text = sentence+"  •  "+effect

func open_target_trial() -> void:
	lesson_voice.stop()
	lesson_panel.hide()
	var trial := preload("res://TargetTrial.gd").new()
	add_child(trial)
	trial.begin(self)

func play_lesson_audio() -> void:
	lesson_voice.stream = preload("res://audio/licao_can/repulsao.wav") if lesson_card == REPEL else BARRIER_VOICE
	lesson_voice.play()

func close_lesson() -> void:
	if lesson_panel == null:
		return
	end_drill()
	lesson_panel.hide()
	lesson_panel.queue_free()
	lesson_panel = null
	lesson_voice.stop()
	if is_instance_valid(sheet):
		sheet.show()
		if sheet is JourneyMap:
			show_journey_map()

func can_cast_barrier() -> bool:
	return playing and is_instance_valid(hero) and barrier_cooldown <= 0.0

func barrier_stop_for_lane(lane: float) -> float:
	var origin := arena.ground(Vector3.ZERO)
	var lane_y := arena.ground(Vector3(0,0,lane)).y-origin.y
	var pixels_per_unit := arena.ground(Vector3.RIGHT).x-origin.x
	return BARRIER_STOP_X + preload("res://InkBarrier.gd").front_offset(lane_y)/pixels_per_unit

func reset_barrier(dissolve := false) -> void:
	barrier_time = 0.0
	arena.set_barrier(BARRIER_X,false,dissolve)

func close_composer() -> void:
	if is_instance_valid(composer):
		composer.hide()
		composer.queue_free()
	composer = null
	card = -1
	phrase_blocks.clear()
	if lesson_panel != null:
		lesson_panel.show()

func select_card(i: int) -> void:
	if not playing or lesson_panel != null:
		return
	if i == BARRIER and (river_step == 2 or world == 3):
		if deck[BARRIER].disabled:
			return
		if river_charge == RepelCharge.READY:
			close_composer()
			river_charge = RepelCharge.SPENT
			raise_barrier()
		elif card != BARRIER:
			open_varied_composer(BARRIER)
		return
	if i == BARRIER and not uses_varied_phrases():
		if can_cast_barrier() and card != BARRIER:
			open_barrier_composer()
		return
	if deck[i].disabled:
		return
	if uses_varied_phrases():
		if i == REPEL and phrase_rematch and repel_charge == RepelCharge.READY:
			close_composer()
			repel_charge = RepelCharge.SPENT
			resolve_card(REPEL)
			var displaced := foes.size()
			banner.text = "Repulsão afastou %d raposa%s." % [displaced,"" if displaced == 1 else "s"]
		elif card != i:
			open_varied_composer(i)
		return
	if i == REPEL:
		open_barrier_composer(REPEL)
		return
	close_composer()
	card = i
	verb_ok = false
	draw_composer()

func draw_composer() -> void:
	if is_instance_valid(composer):
		composer.hide()
		composer.queue_free()
	composer = panel(hud,279,62,722,159)
	var line := "Escolha o verbo" if not verb_ok else str(CARDS[card][1])+"  ______"
	label(composer,line,20,10,555,38,24,PAPER)
	label(composer,str(CARDS[card][3]),20,51,668,30,17,MUTED)
	button(composer,"Fechar",609,12,95,36,close_composer)
	var correct := str(CARDS[card][2] if verb_ok else CARDS[card][1])
	var options: Array[String] = [correct]
	var column := 2 if verb_ok else 1
	for offset in range(1,6):
		var alt := str(CARDS[(card+offset)%6][column])
		if alt not in options:
			options.append(alt)
		if options.size()==3:
			break
	options.shuffle()
	for i in range(options.size()):
		button(composer,options[i],20+i*230,98,217,48,choose.bind(options[i]))

func open_barrier_composer(chosen := BARRIER) -> void:
	close_composer()
	if lesson_panel != null:
		lesson_voice.stop()
		lesson_panel.hide()
	card = chosen
	phrase_choices.assign(REPEL_WORDS if card == REPEL else BARRIER_WORDS)
	phrase_choices.shuffle()
	if phrase_choices == (REPEL_WORDS if chosen == REPEL else BARRIER_WORDS):
		phrase_choices.reverse()
	draw_barrier_composer()

func draw_barrier_composer(feedback := "") -> void:
	if is_instance_valid(composer):
		composer.hide()
		composer.queue_free()
	composer = panel(hud,279,246 if lesson_panel != null else 8,722,232)
	label(composer,"REPULSÃO  /  AFIRMAÇÃO" if card == REPEL else "BARREIRA DE TINTA  /  AFIRMAÇÃO",20,8,560,32,17,SKY)
	button(composer,"Fechar",609,9,95,38,close_composer)
	label(composer,"Diga que o Guardião consegue empurrar as raposas para trás." if card == REPEL else "Diga que o Guardião consegue bloquear as raposas.",20,41,682,25,17,PAPER)
	for i in range(BARRIER_WORDS.size()):
		var slot := button(composer,"",20+i*230,72,217,43,remove_phrase_block.bind(i))
		if i < phrase_blocks.size():
			slot.text = phrase_blocks[i]+"  ×"
		else:
			slot.text = "_____"
			slot.disabled = true
	for i in range(phrase_choices.size()):
		var word := phrase_choices[i]
		var option := button(composer,word,20+i*230,123,217,46,add_phrase_block.bind(word))
		option.disabled = word in phrase_blocks
	label(composer,feedback,20,176,496,49,15,SKY).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var send := button(composer,"Repelir" if card == REPEL else "Erguer barreira",523,178,177,43,submit_barrier_phrase)
	send.disabled = phrase_blocks.size() != BARRIER_WORDS.size()

func add_phrase_block(word: String) -> void:
	phrase_blocks.append(word)
	draw_barrier_composer()

func remove_phrase_block(index: int) -> void:
	phrase_blocks.remove_at(index)
	draw_barrier_composer()

func submit_barrier_phrase() -> void:
	if card not in [BARRIER, REPEL] or phrase_blocks.size() != BARRIER_WORDS.size():
		return
	var practicing := lesson_panel != null
	if not practicing and deck[card].disabled:
		return
	var chosen := card
	var expected := REPEL_WORDS if chosen == REPEL else BARRIER_WORDS
	if phrase_blocks != expected:
		draw_barrier_composer("Comece com The guardian, coloque can e termine com a ação." if practicing else "Reordene os blocos.")
		return
	close_composer()
	if practicing:
		start_drill(chosen)
		return
	if chosen == REPEL:
		resolve_card(REPEL)
		banner.text = "The guardian can push the foxes back."
		return
	raise_barrier()

func raise_barrier() -> void:
	barrier_time = BARRIER_DURATION
	barrier_cooldown = BARRIER_RECHARGE
	arena.set_barrier(BARRIER_X,true)
	banner.text = "Barreira de Tinta ativa." if river_step == 2 or world > 0 else "The guardian can block the foxes.   •   Barreira de Tinta ativa."
	tone(660)
	refresh()

func start_drill(chosen: int) -> void:
	end_drill()
	lesson_panel.hide()
	drill_guardian = arena.creature(false)
	drill_guardian.position = Vector3(-2.4,0.18,0)
	drill_controls = panel(hud,144,58,992,80)
	var cast := button(drill_controls,"Repelir" if chosen == REPEL else "Erguer barreira",256,14,220,52,func():
		if chosen == BARRIER:
			barrier_time = BARRIER_DURATION
			arena.set_barrier(BARRIER_X,true)
		else:
			for fox in drill_foxes:
				fox.position.x += 2.6
				arena.burst(fox.position,Stage.GOLD)
	)
	cast.pressed.connect(func(): cast.disabled = true)
	cast.disabled = true
	button(drill_controls,"Repetir",494,14,196,52,start_drill.bind(chosen))
	button(drill_controls,"Voltar ao treino",708,14,267,52,end_drill)
	var release := button(drill_controls,"Soltar raposas",16,14,222,52,release_drill_foxes.bind(chosen))
	release.pressed.connect(func():
		release.disabled = true
		cast.disabled = false
	)

func release_drill_foxes(chosen: int) -> void:
	for i in range(2):
		var fox := arena.creature(true)
		fox.position = Vector3((-1.6 if chosen == REPEL else 4.3)+i*1.3,0.18,i*1.25)
		drill_foxes.append(fox)

func end_drill() -> void:
	if drill_controls == null:
		return
	drill_controls.hide()
	drill_controls.queue_free()
	drill_controls = null
	drill_guardian.queue_free()
	drill_guardian = null
	for fox in drill_foxes:
		fox.queue_free()
	drill_foxes.clear()
	reset_barrier()
	lesson_panel.show()
	banner.text = ""

func choose(word: String) -> void:
	if card<0 or card==BARRIER or not playing:
		return
	var correct := str(CARDS[card][2] if verb_ok else CARDS[card][1])
	if word != correct:
		banner.text = "Para esta carta, procure “%s”. Tente de novo." % correct
		return
	if not verb_ok:
		verb_ok = true
		draw_composer()
		return
	var chosen := card
	close_composer()
	resolve_card(chosen)

func resolve_card(i: int) -> void:
	banner.text = "%s %s.   •   %s" % [CARDS[i][1],CARDS[i][2],CARDS[i][3]]
	tone(330+i*55)
	match i:
		0:
			hero = arena.creature(false)
			hero.position = Vector3(-2.4,0.18,0)
			hero.scale = Vector3.ONE*0.1
			create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(hero,"scale",Vector3.ONE,0.45)
			arena.burst(hero.position,Stage.JADE)
			banner.text = "O Guardião está na ponte. Prepare Repulsão antes da chegada do grupo." if phrase_rematch else "O Guardião está na ponte. Erga a Barreira de Tinta antes de as raposas cruzarem o meio da ponte."
		1,2,3:
			stance = i
		4:
			integrity = mini(6,integrity+2)
			cooldowns[i] = 10.0
			arena.burst(Vector3(-8.3,0.2,0),Stage.JADE)
		5:
			for f in foes:
				f.position.x = minf(9.0,f.position.x+2.6)
				arena.burst(f.position,Stage.GOLD)
			cooldowns[i] = 9.0
	refresh()

func spawn_fox() -> void:
	var f := arena.creature(true)
	var lane := 0.0 if wave==bridge_wave else (1.65 if spawned%2==0 else -1.65)
	f.position = Vector3(3.5 if wave == 1 and spawned == 0 else 8.5,0.18,lane)
	if phrase_rematch or river_step == 2 or world > 0:
		f.position = Vector3(3.5,0.18,0.0) if spawned == 0 else Vector3(8.2,0.18,(spawned-2)*1.65)
		if spawned > 0:
			f.set_meta("approach_speed",REMATCH_GROUP_SPEED if world == 0 else 2.0+world*0.4)
	f.set_meta("hp",2)
	foes.append(f)
	spawned += 1

func remove_fox(f: Node3D) -> void:
	foes.erase(f)
	f.queue_free()

func nearest(pos: Vector3, radius: float) -> Node3D:
	var target: Node3D = null
	for f in foes:
		var distance := pos.distance_to(f.position)
		if distance < radius:
			radius = distance
			target = f
	return target

func advance_fox(fox: Node3D, fox_speed: float, dt: float, protected_time: float) -> void:
	var next_x := fox.position.x-fox_speed*dt
	if protected_time > 0.0:
		var surface_x := barrier_stop_for_lane(fox.position.z)
		var stop := surface_x-fox_speed*(dt-protected_time)
		if (fox.position.x >= surface_x or is_equal_approx(fox.position.x,surface_x)) and next_x < stop:
			if fox.position.x > surface_x and not is_equal_approx(fox.position.x,surface_x):
				arena.barrier_impact(fox.position.z)
			next_x = stop
	fox.position.x = next_x

func _physics_process(delta: float) -> void:
	if drill_controls != null:
		var protected := minf(delta,barrier_time)
		barrier_time -= protected
		if protected > 0 and barrier_time <= 0:
			reset_barrier(true)
		for i in range(drill_foxes.size()-1,-1,-1):
			var fox := drill_foxes[i]
			advance_fox(fox,1.5,delta,protected)
			if fox.position.x < -8:
				drill_foxes.remove_at(i)
				fox.queue_free()
		return
	if not playing or not is_instance_valid(hero):
		return
	if awaiting_power or (river_step == 2 and river_charge == RepelCharge.EMPTY):
		return
	var dt := delta*(0.18 if card>=0 and slow else 1.0)
	anim += dt
	for i in range(cooldowns.size()):
		cooldowns[i] = maxf(0,cooldowns[i]-dt)
	barrier_cooldown = maxf(0,barrier_cooldown-dt)
	var protected_time := minf(barrier_time,dt)
	if barrier_time > 0.0:
		barrier_time -= dt
		if barrier_time <= 0.0:
			reset_barrier(true)
			banner.text = "A Barreira de Tinta se desfez."
	spawn_time -= dt
	var short_wave := phrase_rematch or river_step == 2 or world > 0
	var wave_limit: int = REMATCH_LIMIT if short_wave else LIMITS[wave]
	if spawned<wave_limit and spawn_time<=0:
		spawn_fox()
		spawn_time = 2.5-wave*0.32
		if short_wave:
			incoming.visible = spawned == 1
			spawn_time = REMATCH_WARNING_TIME if spawned == 1 else REMATCH_GROUP_INTERVAL
			if spawned == 1:
				banner.text = "Uma batedora na ponte. Três raposas vão sair juntas do portal."
			elif spawned == REMATCH_LIMIT:
				banner.text = "Erga a Barreira antes que o grupo cruze o meio da ponte." if river_step == 2 or world == 3 else "O grupo está na ponte. Repulsão ganha espaço quando ele se aproxima."
		elif wave == 1:
			incoming.visible = spawned == 1
			spawn_time = 4.5 if spawned == 1 else 0.55
			if incoming.visible:
				banner.text = "Uma batedora na ponte. Três raposas se agrupam no portal."
	var fox_speed := 1.2+wave*0.17
	for f in foes.duplicate():
		var fox := f as Node3D
		var push := float(fox.get_meta("hit_push",0.0))
		if not is_zero_approx(push):
			var recoil_time := minf(dt,absf(push)/HIT_PUSH_DECELERATION)
			var remaining_push := move_toward(push,0.0,recoil_time*HIT_PUSH_DECELERATION)
			var recoil_distance := (push+remaining_push)*0.5*recoil_time
			advance_fox(fox,-recoil_distance/maxf(dt,0.00001),dt,protected_time)
			fox.position.x = minf(9.0,fox.position.x)
			fox.set_meta("hit_push",remaining_push)
		else:
			advance_fox(fox,fox.get_meta("approach_speed",fox_speed),dt,protected_time)
		var body := fox.get_node("Body") as Node3D
		body.position.y = absf(sin(anim*10+fox.position.x))*0.12
		body.rotation.z = sin(anim*10+fox.position.x)*0.06
		if fox.position.x < -6.2:
			fox.position.z = move_toward(fox.position.z,0,dt*1.5)
		if fox.position.x < -8:
			remove_fox(fox)
			integrity -= 2
			arena.burst(Vector3(-8.3,0.4,0),Color.CORAL)
			if integrity<=0:
				finish(false)
				return
	var home := GUARD_POST if stance==1 else Vector3(-0.5,0.18,0)
	var target := nearest(home,4.3 if stance==1 else 1.55)
	if stance==2:
		target = null
		for f in foes:
			if target==null or f.position.x<target.position.x:
				target = f
	var dest := home
	if target != null:
		# Keep the shield in contact with the enemy instead of walking through its sprite.
		var side := signf(target.position.x-hero.position.x)
		dest = target.position - Vector3(0.95*(facing if is_zero_approx(side) else side),0,0)
	if attack_target != null:
		dest = hero.position
	var previous := hero.position
	var offset := dest - previous
	var acceleration := 26.0
	var desired_speed := minf(GUARDIAN_SPEED,sqrt(2.0*acceleration*offset.length()))
	guardian_velocity = guardian_velocity.move_toward(offset.normalized()*desired_speed,dt*acceleration)
	var movement := guardian_velocity*dt
	if attack_target != null or (offset.length_squared() <= movement.dot(offset)):
		hero.position = dest
		guardian_velocity = Vector3.ZERO
	else:
		hero.position += movement
	var travel := previous.distance_to(hero.position)
	var step_direction := -1.0 if (hero.position.x-previous.x)*facing < 0.0 else 1.0
	stride += step_direction*travel*TAU/2.0
	# Footwork follows the order. The shield follows the enemy, even while backing up.
	var threat := target
	if threat == null:
		for fox in foes:
			if threat == null or fox.position.x < threat.position.x:
				threat = fox
	var swing_finished := SHIELD_INTERVAL-attack_time >= SHIELD_WINDUP+Stage.SHIELD_RECOVERY
	if swing_finished and threat != null:
		var separation := threat.position.x-hero.position.x
		if absf(separation) > 0.12:
			facing = signf(separation)
	attack_time = maxf(0.0,attack_time-dt)
	if attack_target != null and attack_time <= SHIELD_INTERVAL-SHIELD_WINDUP:
		if foes.has(attack_target):
			var contact := attack_target.position-hero.position
			if contact.x*facing >= -0.12 and contact.length() <= SHIELD_RANGE+0.25:
				shield_hit(attack_target)
		attack_target = null
	if target != null and foes.has(target) and attack_time <= 0.0 and hero.position.distance_to(target.position) < SHIELD_RANGE:
		attack_target = target
		attack_time = SHIELD_INTERVAL
	arena.pose_guardian(hero,facing,stride,travel/maxf(dt,0.00001)/GUARDIAN_SPEED,step_direction,
		SHIELD_INTERVAL-attack_time,SHIELD_WINDUP,anim)
	if spawned==wave_limit and foes.is_empty():
		if short_wave or wave==2:
			finish(true)
			return
		wave += 1
		spawned = 0
		spawn_time = 2.6
		banner.text = "Onda %d a caminho. Escolha sua defesa." % (wave+1)
	refresh()

func shield_hit(fox: Node3D) -> void:
	var hp := int(fox.get_meta("hp"))-1
	fox.set_meta("hp",hp)
	arena.shield_impact(fox,facing,hp <= 0)
	tone(145)
	if hp <= 0:
		kills += 1
		remove_fox(fox)
	else:
		fox.set_meta("hit_push",facing*HIT_PUSH_SPEED)

func finish(won: bool) -> void:
	incoming.hide()
	playing = false
	reset_barrier()
	close_composer()
	refresh()
	if world > 0:
		finish_world(won)
		return
	if river_step == 2:
		if won:
			journey_river_won = true
		var notice := "Margem do Rio concluída." if won else "Cristal perdido. Tente a Margem do Rio novamente."
		if not save_profile():
			notice += " Progresso salvo apenas nesta sessão."
		show_journey_map(notice,-1 if won else 3)
		return
	if phrase_rematch:
		if won:
			journey_rematch_won = true
		save_profile()
		var result := "O cristal resistiu à onda." if won else "As raposas chegaram ao cristal."
		if campaign_battle:
			show_journey_map("Revanche concluída." if won else "Cristal perdido. Tente a revanche novamente.",-1 if won else 2)
			return
		show_sheet("Revanche de frases",result,"Jogar de novo",start_phrase_rematch)
		return
	if won:
		var first := not unlocked
		unlocked = true
		var persisted := save_profile()
		if campaign_battle:
			var notice := "Ponte conquistada. Repulsão liberada."
			if not persisted:
				notice += " Progresso salvo apenas nesta sessão."
			show_journey_map(notice)
			return
		var msg := "Carta conquistada: Repulsão. Experimente a carta no Treino e na revanche." if first else "O cristal resistiu às três ondas. Sua carta Repulsão continua disponível."
		if not persisted:
			msg += " A coleção ficará disponível nesta sessão."
		show_sheet("A ponte resistiu",msg,"Jogar revanche",start)
		button(sheet,"Revanche de frases · 1 onda",238,266,493,52,start_phrase_rematch)
	else:
		if campaign_battle:
			save_profile()
			show_journey_map("Cristal perdido. Tente a Ponte de Tinta novamente.",1)
			return
		show_sheet("O cristal se apagou","As raposas atravessaram a defesa. Use Chase para persegui-las ou Guard para defender o cristal.","Tentar novamente",start)
	banner.text = "%d raposas derrotadas." % kills

func tone(hz: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not tones.has(hz):
		var stream := AudioStreamWAV.new()
		stream.mix_rate = 22050
		stream.format = AudioStreamWAV.FORMAT_8_BITS
		var data := PackedByteArray()
		for i in range(3308):
			var t := float(i)/22050
			data.append(int(sin(TAU*hz*t)*50*exp(-23*t)) & 255)
		stream.data = data
		tones[hz] = stream
	sound.stream = tones[hz]
	sound.volume_db = -12
	sound.play()
