extends Panel

const STOPS := [
	["Pátio do Guardião", "Monte uma afirmação de rotina e uma pergunta com can.", Vector2(182,353)],
	["Ponte de Tinta", "Proteja o cristal durante três ondas para conquistar Repulsão.", Vector2(384,237)],
	["Revanche da Ponte", "Use frases com outro vocabulário e resista a uma onda.", Vector2(576,324)],
	["Margem do Rio", "Fale sobre hábitos e sobre o que você não faz.", Vector2(756,206)],
	["Posto de Vigia", "Faça perguntas para descobrir por onde vem a ameaça.", Vector2(946,273)],
	["Portão do Santuário", "Prepare uma reação e combine poderes usando condições.", Vector2(1113,154)]
]

var game
var statuses: Array[bool] = []
var title: Label
var description: Label
var action: Button

func build(bridge, notice: String, selected: int) -> void:
	game = bridge
	statuses = [game.journey_practiced, game.unlocked, game.journey_rematch_won]
	add_theme_stylebox_override("panel",game.style(Color("#132334d9"),game.GOLD))
	game.label(self,"Mapa da jornada",34,16,650,66,40,game.PAPER)
	game.button(self,"Modos de jogo",956,28,224,46,game.intro)
	if not notice.is_empty():
		game.label(self,notice,36,80,890,39,19,game.MINT)
	var path := Line2D.new()
	var points := PackedVector2Array()
	for stop in STOPS:
		points.append(stop[2])
	path.points = points
	path.width = 5.0
	path.default_color = game.GOLD.darkened(0.36)
	path.joint_mode = Line2D.LINE_JOINT_ROUND
	path.antialiased = true
	add_child(path)
	for index in range(STOPS.size()):
		var point: Vector2 = STOPS[index][2]
		var completed := index < statuses.size() and statuses[index]
		var node: Button = game.button(self,"✓" if completed else str(index+1),int(point.x)-25,int(point.y)-25,50,50,select_stop.bind(index))
		var accessible := can_play(index)
		var accent: Color = game.MINT if accessible else game.MUTED.darkened(0.30)
		node.add_theme_stylebox_override("normal",game.style(game.DARK,accent))
		game.label(self,STOPS[index][0],int(point.x)-97,int(point.y)+27,194,32,16,accent).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var current := 0
	while current < statuses.size() and statuses[current]:
		current += 1
	var anchor: Vector2 = STOPS[current][2]
	var atlas := AtlasTexture.new()
	atlas.atlas = preload("res://art/atores.png")
	atlas.region = Rect2(0,0,512,512)
	var knight := TextureRect.new()
	knight.texture = atlas
	knight.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	knight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.place(self,knight,anchor.x-55,anchor.y-133,110,110)

	var info: Panel = game.panel(self,32,419,1148,181)
	title = game.label(info,"",22,11,800,54,28,game.GOLD)
	description = game.label(info,"",22,67,792,83,21,game.PAPER)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action = game.button(info,"",836,56,280,65,Callable())
	select_stop(current if selected < 0 else selected)

func can_play(index: int) -> bool:
	return index == 0 or (index == 1 and (statuses[0] or statuses[1])) or (index == 2 and statuses[1])

func select_stop(index: int) -> void:
	title.text = STOPS[index][0]
	description.text = STOPS[index][1]
	for connected in action.pressed.get_connections():
		action.pressed.disconnect(connected.callable)
	action.disabled = not can_play(index)
	if index < statuses.size() and statuses[index]:
		title.text += " · Concluída"
	match index:
		0:
			action.text = "Praticar no Pátio"
			action.pressed.connect(game.open_journey_practice)
		1:
			action.text = "Duelar na ponte" if can_play(index) else "Conclua o Pátio"
			action.pressed.connect(game.start_journey_battle.bind(false))
		2:
			action.text = "Enfrentar a revanche" if can_play(index) else "Vença a Ponte de Tinta"
			action.pressed.connect(game.start_journey_battle.bind(true))
		_:
			action.text = "Fase futura"
