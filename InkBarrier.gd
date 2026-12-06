extends Node2D

const INK := Color("#0b2a47")
const BLUE := Color("#55cbed")
const LIGHT := Color("#cffbff")
const GOLD := Color("#ffc779")
const HALF_SPAN := 43.0
const HEIGHT := 72.0
const IMPACT_TIME := 0.34

var active := false
var openness := 0.0
var phase := 0.0
var impacts: Array[Vector2] = []


func set_active(enabled: bool, dissolve := false) -> void:
	active = enabled
	if enabled:
		openness = 0.0
		impacts.clear()
		show()
	elif not dissolve:
		openness = 0.0
		impacts.clear()
		hide()


func hit(offset: float) -> void:
	impacts.append(Vector2(offset, 0.0))


func _process(delta: float) -> void:
	if not visible:
		return
	phase += delta
	var target := 1.0 if active else 0.0
	openness = move_toward(openness, target, delta * (5.5 if active else 4.0))
	if not active and openness == 0.0:
		hide()
		return
	for i in range(impacts.size() - 1, -1, -1):
		impacts[i].y += delta
		if impacts[i].y >= IMPACT_TIME:
			impacts.remove_at(i)
	queue_redraw()


func _draw() -> void:
	var alpha := ease(openness, 0.45)
	if alpha == 0.0:
		return
	var height := HEIGHT * alpha
	var near := Vector2(1, HALF_SPAN)
	var far := Vector2(-1, -HALF_SPAN)
	draw_polyline(PackedVector2Array([far, near]), Color(INK, 0.68 * alpha), 22, true)
	draw_polyline(PackedVector2Array([far, near]), Color(BLUE, 0.28 * alpha), 13, true)
	draw_polyline(PackedVector2Array([far, near]), Color(LIGHT, 0.90 * alpha), 2, true)

	# The foot follows the collision plane. The bowed top lets the veil show in profile.
	var crown := PackedVector2Array()
	for i in range(12):
		var from := i / 12.0
		var to := (i + 1) / 12.0
		var a := _foot(from)
		var b := _foot(to)
		var c := _crest(to, height)
		var d := _crest(from, height)
		var shimmer := 0.49 + 0.09 * sin(phase * 5.0 + i * 0.9)
		var base_color := Color(INK, 0.66 * alpha)
		var crest_color := Color(BLUE, shimmer * alpha)
		draw_primitive(PackedVector2Array([a, b, c]), PackedColorArray([base_color, base_color, crest_color]), PackedVector2Array())
		draw_primitive(PackedVector2Array([a, c, d]), PackedColorArray([base_color, crest_color, crest_color]), PackedVector2Array())
		if i == 0:
			crown.append(d)
		crown.append(c)
	for band in [0.30, 0.62]:
		var thread := PackedVector2Array()
		for i in range(13):
			var along := i / 12.0
			var wave := float(band) + 0.035 * sin(phase * 6.0 + along * 8.0)
			thread.append(_foot(along).lerp(crown[i], wave))
		draw_polyline(thread, Color(BLUE, 0.44 * alpha), 1.5, true)
	draw_polyline(crown, Color(BLUE, 0.25 * alpha), 12, true)
	draw_polyline(crown, Color(BLUE, 0.65 * alpha), 4, true)
	draw_polyline(crown, Color(LIGHT, 0.97 * alpha), 1.4, true)
	draw_line(far, crown[0], Color(BLUE, 0.65 * alpha), 2, true)
	draw_line(near, crown[crown.size() - 1], Color(LIGHT, 0.88 * alpha), 2, true)
	_anchor(far, alpha)
	_anchor(near, alpha)

	for impact in impacts:
		var age := impact.y / IMPACT_TIME
		var at := Vector2(2, impact.x - height * 0.24)
		var flash := (1.0 - age) * alpha
		draw_circle(at, 10.0 + 8.0 * age, Color(BLUE, 0.42 * flash), true, -1, true)
		draw_arc(at, 9.0 + 19.0 * age, 0, TAU, 24, Color(LIGHT, flash), 2.2, true)
		draw_line(at - Vector2(0, 12.0 * flash), at + Vector2(0, 12.0 * flash), Color(LIGHT, flash), 2, true)
		for i in range(5):
			var angle := -1.2 + i * 0.6
			var direction := Vector2.from_angle(angle)
			draw_line(at + direction * (6.0 + age * 20.0),
				at + direction * (10.0 + age * 24.0), Color(GOLD, flash), 2.0, true)


func _anchor(at: Vector2, alpha: float) -> void:
	var shape := PackedVector2Array([
		at + Vector2(-11, 0), at + Vector2(0, -5), at + Vector2(11, 0),
		at + Vector2(0, 5),
	])
	draw_colored_polygon(shape, Color(INK, 0.9 * alpha))
	shape.append(shape[0])
	draw_polyline(shape, Color(GOLD, alpha), 1.8, true)


func _foot(along: float) -> Vector2:
	return Vector2(lerpf(-1, 1, along), lerpf(-HALF_SPAN, HALF_SPAN, along))


func _crest(along: float, height: float) -> Vector2:
	var bow := sin(along * PI)
	return _foot(along) + Vector2(-(31.0 + 18.0 * bow) * openness, -height * (0.71 + 0.29 * bow))
