extends Node3D

const JADE := Color("#67ffe5")
const GOLD := Color("#ffce73")
const ACTORS := preload("res://art/atores.png")
const LAND := preload("res://art/ponte.png")
var actors: Array[Node3D] = []
var effects := Node2D.new()
var barrier := Node2D.new()
var phase := 0.0

func ground(p: Vector3) -> Vector2:
	return Vector2(640+p.x*55, 332+p.z*22)

func _ready() -> void:
	var landscape := Sprite2D.new()
	landscape.texture = LAND
	landscape.centered = false
	landscape.scale = Vector2(1280,720)/LAND.get_size()
	landscape.z_index = -100
	var river := ShaderMaterial.new()
	river.shader = preload("res://River.gdshader")
	landscape.material = river
	add_child(landscape)
	effects.z_index = 90
	add_child(effects)
	effects.add_child(barrier)
	barrier.hide()
	var shield := Polygon2D.new()
	shield.polygon = PackedVector2Array([
		Vector2(-13,-77), Vector2(6,-55), Vector2(10,48), Vector2(-9,64),
	])
	shield.color = Color("#589fee60")
	barrier.add_child(shield)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([
		Vector2(-13,-77), Vector2(6,-55), Vector2(10,48), Vector2(-9,64), Vector2(-13,-77),
	])
	edge.width = 3
	edge.default_color = Color("#a5deff")
	edge.antialiased = true
	barrier.add_child(edge)

func set_barrier(x: float, active: bool) -> void:
	barrier.position = ground(Vector3(x,0,0))
	barrier.visible = active

func creature(fox: bool) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.set_meta("fox",fox)
	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)
	var view := Node2D.new()
	view.name = "Art"
	root.add_child(view)
	var shadow := Polygon2D.new()
	var outline := PackedVector2Array()
	for i in range(24):
		var a := TAU*i/24.0
		outline.append(Vector2(cos(a)*42,sin(a)*9))
	shadow.polygon = outline
	shadow.color = Color("#120b1e77")
	view.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = ACTORS
	sprite.hframes = 3
	sprite.vframes = 2
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.add_child(sprite)
	actors.append(root)
	root.tree_exiting.connect(func(): actors.erase(root))
	return root

func _process(delta: float) -> void:
	phase += delta
	for a in actors:
		var fox: bool = a.get_meta("fox")
		var v := a.get_node("Art") as Node2D
		var b := a.get_node("Body") as Node3D
		var sprite := v.get_node("Sprite") as Sprite2D
		var pos := ground(a.position)
		var moving := b.position.y > 0.005
		if not fox and absf(v.position.x-pos.x)>0.06 and v.position.x>0:
			sprite.flip_h = pos.x<v.position.x
		v.position = pos
		v.z_index = 10+int(a.position.z*4)
		v.scale = Vector2.ONE*(1.0+a.position.z*0.035)*a.scale.x
		var beat := int((phase*8 if not fox else -a.position.x*5)+60)%3
		var pose := 0
		if fox:
			pose = 3+posmod(beat,3)
		elif b.rotation.z < -0.025:
			pose = 2
		elif moving:
			pose = posmod(beat,2)
		sprite.frame = pose
		var ratio := 0.31 if fox else 0.43
		sprite.scale = Vector2.ONE*ratio
		sprite.position = Vector2(0,-(161 if fox else 204)*ratio-b.position.y*16)
		sprite.rotation = b.rotation.z*0.26
		if not fox:
			sprite.position.y += sin(phase*3)*1.2

func burst(pos: Vector3, color: Color) -> void:
	var origin := ground(pos)
	var ring := Line2D.new()
	ring.width = 3
	ring.default_color = color
	for i in range(41):
		var a := TAU*i/40.0
		ring.add_point(Vector2(cos(a)*45,sin(a)*12))
	ring.position = origin
	effects.add_child(ring)
	var tween := create_tween().set_parallel()
	tween.tween_property(ring,"scale",Vector2(1.7,1.7),0.42)
	tween.tween_property(ring,"modulate:a",0.0,0.42)
	tween.chain().tween_callback(ring.queue_free)
	for i in range(10):
		var spark := Polygon2D.new()
		spark.polygon = PackedVector2Array([Vector2(0,-5),Vector2(2,0),Vector2(0,5),Vector2(-2,0)])
		spark.color = color
		spark.position = origin+Vector2(cos(i*2.4)*30,-6)
		effects.add_child(spark)
		var t := create_tween().set_parallel()
		t.tween_property(spark,"position",spark.position+Vector2(cos(i*2.4)*33,-32-i%3*18),0.4)
		t.tween_property(spark,"modulate:a",0.0,0.4)
		t.chain().tween_callback(spark.queue_free)
