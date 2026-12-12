extends Node2D

# Atmospheric details sit behind the actors and stay off the playable lane.
var level := 0
var clock := 0.0

func set_world(value: int) -> void:
	level = value
	clock = 0.0
	visible = level >= 2
	set_process(visible)
	queue_redraw()

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	if level == 2:
		draw_echoes()
	elif level == 3:
		draw_seal()

func draw_echoes() -> void:
	var letters := "THEARCHIVEOFECHOES"
	for i in range(letters.length()):
		var travel := fposmod(i*0.273+clock*0.061,1.0)
		var point := Vector2(66+i*67+sin(clock*0.65+i)*16,271-travel*246)
		var strength := sin(travel*PI)
		draw_circle(point,12,Color(0.49,0.34,0.97,0.2*strength))
		draw_string(ThemeDB.fallback_font,point+Vector2(-6,7),letters[i],
			HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(0.96,0.86,1.0,0.89*strength))

func draw_seal() -> void:
	var origin := Vector2(1126,192)
	var ink := Color("#ffd48f")
	draw_set_transform(origin,clock*0.13)
	draw_arc(Vector2.ZERO,75,0,TAU,96,Color(ink,0.23),8,true)
	draw_arc(Vector2.ZERO,75,0,TAU,96,ink,1.6,true)
	draw_arc(Vector2.ZERO,88,0,TAU,112,Color(ink,0.72),1.2,true)
	for i in range(36):
		var direction := Vector2.RIGHT.rotated(i*TAU/36)
		if i%6 == 0:
			var side := direction.orthogonal()*5
			draw_colored_polygon(PackedVector2Array([direction*70,direction*82+side,direction*95,direction*82-side]),ink)
		else:
			draw_line(direction*80,direction*85,ink,1.4,true)
