extends Control

var kind := 0
const COLORS := [Color("#eabc72"),Color("#65cbbb"),Color("#f08f68"),Color("#9db1eb"),Color("#7ed8b1"),Color("#d8a2df")]

func _draw() -> void:
	var c: Color = COLORS[kind]
	var center := size/2
	draw_set_transform(center)
	draw_colored_polygon(PackedVector2Array([Vector2(-17,-12),Vector2(0,-22),Vector2(17,-12),Vector2(17,12),Vector2(0,22),Vector2(-17,12)]),Color(c,0.14))
	var points: PackedVector2Array
	match kind:
		0:
			points = PackedVector2Array([Vector2(-11,-7),Vector2(-6,3),Vector2(0,-10),Vector2(6,3),Vector2(11,-7),Vector2(8,9),Vector2(-8,9),Vector2(-11,-7)])
		1:
			points = PackedVector2Array([Vector2(0,-12),Vector2(10,-7),Vector2(8,4),Vector2(0,12),Vector2(-8,4),Vector2(-10,-7),Vector2(0,-12)])
		2:
			points = PackedVector2Array([Vector2(-11,-10),Vector2(0,-4),Vector2(11,-10),Vector2(8,3),Vector2(0,11),Vector2(-8,3),Vector2(-11,-10)])
		3:
			points = PackedVector2Array([Vector2(-10,10),Vector2(-10,-9),Vector2(-5,-9),Vector2(-5,-4),Vector2(0,-4),Vector2(0,-9),Vector2(6,-9),Vector2(6,-4),Vector2(10,-4),Vector2(10,10),Vector2(-10,10)])
		4:
			points = PackedVector2Array([Vector2(0,-13),Vector2(9,0),Vector2(0,13),Vector2(-9,0),Vector2(0,-13)])
			draw_line(Vector2(-5,0),Vector2(5,0),c,2,true)
		5:
			points = PackedVector2Array([Vector2(-10,9),Vector2(0,0),Vector2(-10,-9)])
			draw_polyline(PackedVector2Array([Vector2(0,9),Vector2(10,0),Vector2(0,-9)]),c,2,true)
	draw_polyline(points,c,2,true)
