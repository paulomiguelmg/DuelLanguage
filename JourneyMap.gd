extends Panel

const STOPS := [
	["Pátio do Guardião", "Monte uma afirmação de rotina e uma pergunta com can.", Vector2(112,346)],
	["Ponte de Tinta", "Proteja o cristal durante três ondas para conquistar Repulsão.", Vector2(310,282)],
	["Revanche da Ponte", "Use frases com outro vocabulário e resista a uma onda.", Vector2(508,346)],
	["Margem do Rio", "Fale sobre hábitos e sobre o que você não faz.", Vector2(706,282)],
	["Posto de Vigia", "Faça perguntas para descobrir por onde vem a ameaça.", Vector2(904,346)],
	["Portão do Santuário", "Prepare uma reação e combine poderes usando condições.", Vector2(1102,282)]
]
const STOP_SIZE := Vector2i(178,96)

var game
var statuses: Array[bool] = []
var title: Label
var description: Label
var action: Button
var stop_buttons: Array[Button] = []
var recommended_stop := -1

func build(bridge, notice: String, selected: int) -> void:
	game = bridge
	statuses = [game.journey_practiced, game.unlocked, game.journey_rematch_won, game.journey_river_won]
	add_theme_stylebox_override("panel",game.style(Color("#102234eb"),game.GOLD))
	game.label(self,"Mapa da jornada",34,13,650,61,40,game.PAPER)
	game.button(self,"Modos de jogo",956,24,224,65,game.intro)
	var completion_count: int = statuses.count(true)
	game.label(self,"%d de %d etapas concluídas" % [completion_count,statuses.size()],
		36,73,870,34,20,game.MINT)
	if not notice.is_empty():
		game.label(self,notice,36,112,1144,34,19,game.PAPER)
	for index in range(statuses.size()):
		if not statuses[index] and can_play(index):
			recommended_stop = index
			break
	add_route()
	for index in range(STOPS.size()):
		var point: Vector2 = STOPS[index][2]
		var completed := index < statuses.size() and statuses[index]
		var node: Button = game.button(self,"✓" if completed else str(index+1),int(point.x)-89,int(point.y)-48,
			STOP_SIZE.x,STOP_SIZE.y,select_stop.bind(index))
		for color_name in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
			node.add_theme_color_override(color_name,Color.TRANSPARENT)
		node.tooltip_text = STOPS[index][0]+" • "+stop_status(index)
		stop_buttons.append(node)

		var heading: Label = game.label(node,STOPS[index][0],4,10,STOP_SIZE.x-8,37,16,game.PAPER)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var state: Label = game.label(node,stop_status(index),4,48,STOP_SIZE.x-8,32,17,stop_accent(index))
		state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		state.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var suggested_index := recommended_stop if recommended_stop >= 0 else statuses.size()
	add_guardian(STOPS[suggested_index][2])

	var info: Panel = game.panel(self,32,421,1148,173)
	title = game.label(info,"",22,14,800,53,29,game.GOLD)
	description = game.label(info,"",22,73,792,87,22,game.PAPER)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action = game.button(info,"",836,56,280,70,Callable())
	select_stop(suggested_index if selected < 0 else selected)

func add_route() -> void:
	for index in range(STOPS.size()-1):
		var path := Line2D.new()
		path.points = PackedVector2Array([STOPS[index][2],STOPS[index+1][2]])
		var visited := index < statuses.size() and statuses[index]
		path.width = 5.0 if visited else 3.0
		path.default_color = game.MINT.darkened(0.25) if visited else Color("#567088")
		path.antialiased = true
		add_child(path)

func add_guardian(anchor: Vector2) -> void:
	var portrait := AtlasTexture.new()
	portrait.atlas = preload("res://art/atores.png")
	portrait.region = Rect2(0,0,512,512)
	var knight := TextureRect.new()
	knight.texture = portrait
	knight.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	knight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.place(self,knight,anchor.x-45,anchor.y-128,90,90)

func can_play(index: int) -> bool:
	return index == 0 or (index == 1 and (statuses[0] or statuses[1])) or (index == 2 and statuses[1]) or (index == 3 and statuses[2])

func stop_status(index: int) -> String:
	if index >= statuses.size():
		return "Fase futura"
	if statuses[index]:
		return "✓ Concluída"
	if index == recommended_stop:
		return "Indicada"
	return "Disponível" if can_play(index) else "Bloqueada"

func stop_accent(index: int) -> Color:
	if index == recommended_stop:
		return game.GOLD
	return game.MINT if can_play(index) else game.MUTED

func select_stop(index: int) -> void:
	title.text = STOPS[index][0]
	description.text = STOPS[index][1]
	for node_index in range(stop_buttons.size()):
		var node := stop_buttons[node_index]
		var accent := stop_accent(node_index)
		var selected := index == node_index
		var edge := accent if selected or node_index == recommended_stop else accent.darkened(0.38)
		var background := Color("#283e54") if selected else Color("#152a3e")
		var normal: StyleBoxFlat = game.style(background,edge)
		normal.set_border_width_all(3 if selected else 1)
		node.add_theme_stylebox_override("normal",normal)
		node.add_theme_stylebox_override("hover",normal)
		node.add_theme_stylebox_override("pressed",normal)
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
		3:
			action.text = "Jogar Margem do Rio" if can_play(index) else "Conclua a Revanche"
			action.pressed.connect(game.open_river_lesson)
		_:
			action.text = "Fase futura"
