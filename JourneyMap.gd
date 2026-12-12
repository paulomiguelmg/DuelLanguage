extends Panel

const STOPS := [
	["Pátio do Guardião", "O Guardião reconhece o viajante pelos hábitos. Conte o que você faz e monte uma pergunta com can para pedir ajuda.", Vector2(100,347)],
	["Ponte de Tinta", "Proteja o cristal durante três ondas para conquistar Repulsão.", Vector2(232,270)],
	["Revanche da Ponte", "Use frases com outro vocabulário e resista a uma onda.", Vector2(364,347)],
	["Margem do Rio", "Fale sobre hábitos e use uma negação para corrigir uma pista falsa.", Vector2(496,270)],
	["Posto de Vigia", "A Raposa do Eclipse guarda uma lembrança. Peça ajuda e combine poderes para recuperá-la.", Vector2(628,347)],
	["Porto da Névoa", "Uma testemunha precisa contar o que aconteceu ontem no cais. Use o passado simples para reconstituir a travessia.", Vector2(780,270)],
	["Arquivo dos Ecos", "O arquivo procura alguém com experiência. Use o present perfect para relatar o que já fez.", Vector2(939,347)],
	["Portão do Santuário", "Os relatos divergem. Use o past perfect para descobrir qual acontecimento veio primeiro.", Vector2(1099,270)]
]
const WORLDS := [
	["A1", "Vale de Tinta", Color("#7bd8bf"), 32, 664],
	["A2", "Porto da Névoa", Color("#93c6f3"), 702, 156],
	["B1", "Arquivo dos Ecos", Color("#cfb2fc"), 862, 155],
	["B2", "Portão do Santuário", Color("#f2bd78"), 1021, 159]
]
const PLAY_LABELS := [
	"Iniciar tutorial", "Duelar na ponte", "Enfrentar a revanche", "Jogar Margem do Rio",
	"Enfrentar a Raposa do Eclipse", "Jogar Porto da Névoa", "Jogar Arquivo dos Ecos", "Jogar Portão do Santuário"
]
const LOCK_LABELS := [
	"", "Conclua o Pátio", "Vença a Ponte de Tinta", "Conclua a Revanche",
	"Conclua a Margem do Rio", "Vença a Raposa do Eclipse", "Conclua o Porto da Névoa", "Conclua o Arquivo dos Ecos"
]
const MAP_AREA := Rect2(32,130,1148,324)
const BUTTON_TEXT_COLORS := ["font_color","font_hover_color","font_pressed_color","font_focus_color"]

var game
var statuses: Array[bool] = []
var title: Label
var description: Label
var action: Button
var stop_buttons: Array[Button] = []
var world_buttons: Array[Button] = []
var recommended_stop := -1
var selected_stop := 0

func build(bridge, notice: String, selected: int) -> void:
	game = bridge
	statuses = [game.journey_practiced, game.unlocked, game.journey_rematch_won, game.journey_river_won, game.boss_won]
	statuses.append_array(game.world_wins)
	for index in range(STOPS.size()):
		if not statuses[index] and can_play(index):
			recommended_stop = index
			break

	add_theme_stylebox_override("panel",game.style(Color("#101c2b"),Color("#6d5b48")))
	game.label(self,"Mapa da jornada",32,13,660,62,40,game.PAPER)
	game.label(self,"%d de %d etapas concluídas" % [statuses.count(true),STOPS.size()],34,76,420,28,18,game.MINT)
	game.button(self,"Testar chefe",793,32,177,53,game.open_boss.bind(true))
	game.button(self,"Modos de jogo",982,32,198,53,game.intro)

	var terrain := Panel.new()
	terrain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	terrain.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	game.place(self,terrain,MAP_AREA.position.x,MAP_AREA.position.y,MAP_AREA.size.x,MAP_AREA.size.y)
	terrain.draw.connect(draw_terrain.bind(terrain))

	for world in range(WORLDS.size()):
		var region: Array = WORLDS[world]
		var name_font_size := 16 if world == 0 else 13
		var world_name := "%s · %s" % [region[0],region[1]]
		var tab: Button = game.button(self,"",region[3],130,region[4],52,select_world.bind(world))
		tab.tooltip_text = world_name
		centered_label(tab,region[0],0,3,region[4],21,16,region[2])
		centered_label(tab,region[1],0,22,region[4],23,name_font_size,game.PAPER)
		world_buttons.append(tab)

	for index in range(STOPS.size()):
		add_stop(index)

	var suggested_index := recommended_stop if recommended_stop >= 0 else STOPS.size()-1
	add_guardian(STOPS[suggested_index][2])

	var info: Panel = game.panel(self,32,475,1148,123)
	info.add_theme_stylebox_override("panel",game.style(Color("#172637"),Color("#32475a")))
	if not notice.is_empty():
		var message: Label = game.label(self,notice,36,449,1140,23,16,game.MINT)
		message.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title = game.label(info,"",22,10,769,45,28,game.GOLD)
	description = game.label(info,"",22,58,767,52,18,game.PAPER)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action = game.button(info,"",799,35,326,56,Callable())
	select_stop(suggested_index if selected < 0 else selected)

func add_stop(index: int) -> void:
	var point: Vector2 = STOPS[index][2]
	var accent := stop_accent(index)
	var node: Button = game.button(self,str(index+1),int(point.x)-66,int(point.y)-23,132,97,select_stop.bind(index))
	for color_name in BUTTON_TEXT_COLORS:
		node.add_theme_color_override(color_name,Color.TRANSPARENT)
	node.tooltip_text = STOPS[index][0]+" · "+stop_status(index)
	node.draw.connect(draw_pin.bind(node,index))
	centered_label(node,"✓" if statuses[index] else str(index+1),0,2,132,41,19,accent)
	var name_size := 13 if index == 2 or index == 7 else 15
	centered_label(node,STOPS[index][0],0,46,132,22,name_size,game.PAPER)
	centered_label(node,stop_status(index),0,69,132,21,13,accent)
	stop_buttons.append(node)

func centered_label(parent: Control, words: String, x: int, y: int, w: int, h: int, font_size: int, color: Color) -> void:
	var caption: Label = game.label(parent,words,x,y,w,h,font_size,color)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE

func draw_terrain(terrain: Panel) -> void:
	terrain.draw_rect(Rect2(Vector2.ZERO,MAP_AREA.size),Color("#111e2b"))
	for world in range(WORLDS.size()):
		var region: Array = WORLDS[world]
		var accent: Color = region[2]
		var bounds := Rect2(float(region[3])-MAP_AREA.position.x,52.0,float(region[4]),272.0)
		terrain.draw_rect(bounds,Color("#152536").lerp(accent,0.065))
		terrain.draw_rect(bounds,Color(accent,0.18),false,1.0)
		var hills := 4 if world == 0 else 1
		for hill in range(hills):
			var center := bounds.position+Vector2(bounds.size.x*(hill+0.5)/hills,141.0+sin(hill*2.0+world)*47.0)
			for ring in range(5):
				var contour := PackedVector2Array()
				for step in range(49):
					var angle := TAU*step/48.0
					var radius := (ring+2)*8.0+sin(angle*3.0+world+hill)*5.0
					contour.append(center+Vector2(cos(angle)*radius, sin(angle)*radius*0.66))
				terrain.draw_polyline(contour,Color(accent,0.12),1.0,true)
		for dot in range(24 if world == 0 else 6):
			var mark := bounds.position+Vector2(13.0+fposmod(dot*37.0,bounds.size.x-25.0),16.0+fposmod(dot*61.0+world*21.0,239.0))
			terrain.draw_circle(mark,1.2,Color(accent,0.26),true,-1.0,true)

	for index in range(STOPS.size()-1):
		var start: Vector2 = STOPS[index][2]-MAP_AREA.position
		var finish: Vector2 = STOPS[index+1][2]-MAP_AREA.position
		var reach := (finish.x-start.x)*0.48
		var route := PackedVector2Array()
		for step in range(25):
			route.append(start.bezier_interpolate(start+Vector2(reach,0),finish-Vector2(reach,0),finish,step/24.0))
		var visited := statuses[index]
		var trail := world_accent(index) if visited else Color("#7890a4")
		terrain.draw_polyline(route,Color("#111e2b"),10.0,true)
		terrain.draw_polyline(route,Color(trail,0.53),4.0 if visited else 2.0,true)
		for step in range(4,23,4):
			terrain.draw_circle(route[step],2.4,trail,true,-1.0,true)

func draw_pin(node: Button,index: int) -> void:
	var accent := stop_accent(index)
	var center := Vector2(66,23)
	if index == selected_stop or index == recommended_stop:
		node.draw_circle(center,23.0,Color(accent,0.22),true,-1.0,true)
	node.draw_circle(center,19.0,Color("#111e2b"),true,-1.0,true)
	node.draw_arc(center,18.0,0,TAU,40,accent,2.0,true)

func add_guardian(anchor: Vector2) -> void:
	var portrait := AtlasTexture.new()
	portrait.atlas = preload("res://art/atores.png")
	portrait.region = Rect2(0,0,512,512)
	var knight := TextureRect.new()
	knight.texture = portrait
	knight.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	knight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.place(self,knight,anchor.x-42,anchor.y-92,84,84)

func stop_world(index: int) -> int:
	return maxi(0,index-4)

func world_accent(index: int) -> Color:
	return WORLDS[stop_world(index)][2]

func can_play(index: int) -> bool:
	if index == 0:
		return true
	if index == 1:
		return statuses[0] or statuses[1]
	return statuses[index-1]

func stop_status(index: int) -> String:
	if statuses[index]:
		return "Concluída"
	if index == recommended_stop:
		return "Indicada"
	return "Disponível" if can_play(index) else "Bloqueada"

func stop_accent(index: int) -> Color:
	if index == recommended_stop:
		return game.GOLD
	return world_accent(index) if can_play(index) or statuses[index] else game.MUTED

func select_world(world: int) -> void:
	if stop_world(selected_stop) == world:
		return
	if world == 0:
		select_stop(recommended_stop if recommended_stop in range(5) else 0)
	else:
		select_stop(world+4)

func select_stop(index: int) -> void:
	selected_stop = clampi(index,0,STOPS.size()-1)
	var stop: Array = STOPS[selected_stop]
	title.text = stop[0]+(" · Concluída" if statuses[selected_stop] else "")
	description.text = stop[1]
	for world in range(world_buttons.size()):
		var tab := world_buttons[world]
		var accent: Color = WORLDS[world][2]
		var active := world == stop_world(selected_stop)
		tab.add_theme_stylebox_override("normal",game.style(Color("#172637").lerp(accent,0.17 if active else 0.06),accent if active else accent.darkened(0.55)))
		tab.add_theme_stylebox_override("hover",game.style(Color("#263d50"),accent))
		tab.add_theme_stylebox_override("pressed",game.style(Color("#263d50"),accent))
	for node_index in range(stop_buttons.size()):
		var node := stop_buttons[node_index]
		var accent := stop_accent(node_index)
		var active := selected_stop == node_index
		node.add_theme_stylebox_override("normal",game.style(Color("#142333ed") if active else Color.TRANSPARENT,Color(accent,0.5) if active else Color.TRANSPARENT))
		node.add_theme_stylebox_override("hover",game.style(Color("#22394ceb"),accent))
		node.add_theme_stylebox_override("pressed",game.style(Color("#22394c"),accent))
		node.queue_redraw()

	for connected in action.pressed.get_connections():
		action.pressed.disconnect(connected.callable)
	action.disabled = not can_play(selected_stop)
	action.text = LOCK_LABELS[selected_stop] if action.disabled else PLAY_LABELS[selected_stop]
	action.add_theme_stylebox_override("normal",game.style(Color("#1c3041").lerp(world_accent(selected_stop),0.20),world_accent(selected_stop)))
	match selected_stop:
		0:
			action.pressed.connect(game.open_journey_practice)
		1:
			action.pressed.connect(game.start_journey_battle.bind(false))
		2:
			action.pressed.connect(game.start_journey_battle.bind(true))
		3:
			action.pressed.connect(game.open_river_lesson)
		4:
			action.pressed.connect(game.open_boss)
		_:
			action.pressed.connect(game.open_world.bind(stop_world(selected_stop)))
