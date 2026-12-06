extends Node2D

const ROWS := 7
const COLUMNS := 12
const RADIUS := 89.0
const HALF_SPAN := 48.0
const HEIGHT := 98.0
const ARC := 2.22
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


# The front of the curved wall is also the contact surface for each lane.
static func front_offset(lane_y: float) -> float:
	var angle := asin(clampf(lane_y / HALF_SPAN, -1.0, 1.0))
	return RADIUS * (cos(angle) - 1.0)


func point(angle: float, height: float) -> Vector2:
	return Vector2(RADIUS * (cos(angle) - 1.0), HALF_SPAN * sin(angle) - height)


func _draw() -> void:
	var visible_rows := openness * (ROWS + 1)
	for row in range(ROWS + 1):
		var growth := clampf(visible_rows - row, 0.0, 1.0)
		if growth <= 0.01:
			break
		var stagger := 0.5 * (row % 2)
		for column in range(-1, COLUMNS):
			var lo := maxf(0, column + stagger)
			var hi := minf(COLUMNS, column + stagger + 1.0)
			if hi <= lo or (row == ROWS and column % 2 != 0):
				continue
			draw_brick(row, lo, hi, growth)

	for impact in impacts:
		var age := impact.y / IMPACT_TIME
		var at := Vector2(front_offset(impact.x), impact.x - 26)
		var flash := 1.0 - age
		draw_circle(at, 5 * flash, Color(1, 1, 1, flash))
		draw_arc(at, 5 + 19 * age, 0, TAU, 32, Color(0.7, 0.92, 1, flash), 2, true)


func draw_brick(row: int, lo: float, hi: float, growth: float) -> void:
	var left := lerpf(-ARC, ARC, lo / COLUMNS)
	var right := lerpf(-ARC, ARC, hi / COLUMNS)
	var height := HEIGHT / ROWS
	var bottom := row * height
	var top := bottom + height * growth * (0.63 if row == ROWS else 1.0)
	var middle := (left + right) * 0.5
	var center := point(middle, (bottom + top) * 0.5)
	var pulse := 0.0
	for impact in impacts:
		var hit_point := Vector2(front_offset(impact.x), impact.x - 26)
		var distance := center.distance_to(hit_point)
		pulse = maxf(pulse, (1.0 - impact.y / IMPACT_TIME) * exp(-absf(distance - impact.y * 125.0) / 22.0))
	var face := Color("#204da2").lerp(Color("#a8dcff"), pulse)
	face.a = (0.33 + 0.08 * sin(phase * 2 + middle + row * 0.65) + 0.25 * pulse) * growth
	var outline := PackedVector2Array([point(left, bottom), point(middle, bottom), point(right, bottom),
		point(right, top), point(middle, top), point(left, top)])
	# Draw each half independently where the cylindrical silhouette folds back.
	for angle_pair in [[left, middle], [middle, right]]:
		var a: float = angle_pair[0]
		var b: float = angle_pair[1]
		draw_primitive(PackedVector2Array([point(a,bottom),point(b,bottom),point(b,top),point(a,top)]),
			PackedColorArray([face,face,face,face]), PackedVector2Array())
	outline.append(outline[0])
	draw_polyline(outline, Color(0.23, 0.53, 1.0, 0.27 * growth), 4.4, true)
	draw_polyline(outline, Color(0.76 + pulse * 0.24, 0.90, 1.0, 0.88 * growth), 1.35, true)
