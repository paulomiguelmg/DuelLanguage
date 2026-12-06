extends Node3D

const JADE := Color("#67ffe5")
const GOLD := Color("#ffce73")
const ACTORS := preload("res://art/atores.png")
const LAND := preload("res://art/ponte.png")
var actors: Array[Node3D] = []
var effects := Node2D.new()
var barrier := preload("res://InkBarrier.gd").new()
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

func set_barrier(x: float, active: bool, dissolve := false) -> void:
	barrier.position = ground(Vector3(x,0,0))
	barrier.set_active(active,dissolve)

func barrier_impact(lane: float) -> void:
	barrier.hit(ground(Vector3(0,0,lane)).y-barrier.position.y)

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
	if not fox:
		sprite.scale = Vector2.ONE*0.43
		sprite.position.y = -204*0.43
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
		v.position = pos
		v.z_index = 10+int(a.position.z*4)
		v.scale = Vector2.ONE*(1.0+a.position.z*0.035)*a.scale.x
		if fox:
			sprite.frame = 3+posmod(int(-a.position.x*5+60),3)
			sprite.scale = Vector2.ONE*0.31
			sprite.position = Vector2(0,-161*0.31-b.position.y*16)
			sprite.rotation = b.rotation.z*0.26

func pose_guardian(actor: Node3D, facing: float, stride: float, pace: float, cooldown: float, clock: float) -> void:
	var sprite := actor.get_node("Art/Sprite") as Sprite2D
	var step := sin(stride)
	var lift := absf(step)*3.4*pace
	var reach := 0.0
	sprite.flip_h = facing < 0
	sprite.frame = 1 if pace > 0.12 and step > -0.28 else 0
	if cooldown > 0.40:
		# Shield connects on the damage tick, then settles back over a quarter second.
		reach = smoothstep(0.40,0.66,cooldown)
		sprite.frame = 2
	elif cooldown > 0 and cooldown < 0.11:
		reach = -0.22*(1.0-cooldown/0.11)
	sprite.scale = Vector2.ONE*0.43
	sprite.position = Vector2(facing*(10.0*reach+1.4*step*pace),-204*0.43-lift+sin(clock*2.6)*(1.0-pace))
	sprite.rotation = facing*(0.045*reach+0.018*step*pace)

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
