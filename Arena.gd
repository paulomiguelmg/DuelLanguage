extends Node3D

const SHIELD_RECOVERY := 0.24
const JADE := Color("#67ffe5")
const GOLD := Color("#ffce73")
const ACTORS := preload("res://art/atores.png")
const LAND := preload("res://art/ponte.png")
var actors: Array[Node3D] = []
var effects := Node2D.new()
var barrier := preload("res://InkBarrier.gd").new()
var phase := 0.0
var landscape := Sprite2D.new()
var world_light := preload("res://WorldLight.gd").new()

func ground(p: Vector3) -> Vector2:
	return Vector2(640+p.x*55, 332+p.z*22)

func _ready() -> void:
	landscape.texture = LAND
	landscape.centered = false
	landscape.scale = Vector2(1280,720)/LAND.get_size()
	landscape.z_index = -100
	var river := ShaderMaterial.new()
	river.shader = preload("res://River.gdshader")
	landscape.material = river
	add_child(landscape)
	world_light.z_index = -90
	add_child(world_light)
	set_world(0)
	effects.z_index = 90
	add_child(effects)
	effects.add_child(barrier)
	barrier.hide()

func set_world(level: int) -> void:
	world_light.set_world(level)
	landscape.material.set_shader_parameter("world",level)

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
		var gait := ShaderMaterial.new()
		gait.shader = preload("res://GuardianWalk.gdshader")
		sprite.material = gait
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

func pose_guardian(actor: Node3D, facing: float, stride: float, pace: float, step_direction: float, swing: float, windup: float, clock: float) -> void:
	var sprite := actor.get_node("Art/Sprite") as Sprite2D
	var step := sin(stride)
	var lift := (1.0-cos(2.0*stride))*1.6*pace
	var reach := 0.0
	var attack_pose := false
	if swing < windup:
		var progress := swing / windup
		reach = -0.35*smoothstep(0.0,0.6,progress) + 1.35*smoothstep(0.6,1.0,progress)
		attack_pose = progress > 0.72
	elif swing < windup+SHIELD_RECOVERY:
		reach = 1.0-smoothstep(windup,windup+SHIELD_RECOVERY,swing)
		attack_pose = reach > 0.24
	sprite.flip_h = facing < 0
	sprite.frame = 2 if attack_pose else 0
	var gait := sprite.material as ShaderMaterial
	gait.set_shader_parameter("stride",stride)
	gait.set_shader_parameter("pace",pace)
	var breathe := sin(clock*2.6)*(1.0-pace)
	var stretch := (0.012*cos(2.0*stride)*pace + 0.003*breathe)
	sprite.scale = Vector2(1.0-stretch,1.0+stretch)*0.43
	sprite.rotation = facing*(0.045*reach + (0.014*step_direction+0.012*step)*pace)
	var foot_offset := Vector2(0,204*sprite.scale.y).rotated(sprite.rotation)
	sprite.position = Vector2(facing*(14.0*reach+2.5*step*pace),-lift) - foot_offset


func shield_impact(fox: Node3D, facing: float, defeated: bool) -> void:
	var sprite := fox.get_node("Art/Sprite") as Sprite2D
	var origin := ground(fox.position)+Vector2(-facing*22,-32)
	var flare := Line2D.new()
	flare.points = PackedVector2Array([Vector2(11,-25),Vector2(-3,-10),Vector2(3,0),
		Vector2(-7,10),Vector2(4,23)])
	flare.position = origin
	flare.scale.x = facing
	flare.width = 4.0
	flare.default_color = Color("#fff3cc")
	flare.antialiased = true
	effects.add_child(flare)
	var flash := flare.create_tween()
	flash.tween_property(flare,"modulate:a",0.0,0.16)
	flash.tween_callback(flare.queue_free)

	for i in range(5):
		var spark := Line2D.new()
		spark.points = PackedVector2Array([Vector2.ZERO,Vector2(facing*10,(i-2)*3)])
		spark.position = origin
		spark.width = 2.5
		spark.default_color = GOLD
		spark.antialiased = true
		effects.add_child(spark)
		var motion := spark.create_tween().set_parallel()
		motion.tween_property(spark,"position",origin+Vector2(facing*(15+abs(i-2)*5),(i-2)*13),0.2)
		motion.tween_property(spark,"modulate:a",0.0,0.2)
		motion.chain().tween_callback(spark.queue_free)

	if defeated:
		var silhouette := Sprite2D.new()
		silhouette.texture = sprite.texture
		silhouette.hframes = sprite.hframes
		silhouette.vframes = sprite.vframes
		silhouette.frame = sprite.frame if sprite.frame >= 3 else 3
		silhouette.position = ground(fox.position)+Vector2(0,-49)
		silhouette.scale = Vector2.ONE*0.31
		silhouette.self_modulate = Color("#ffd5a2")
		effects.add_child(silhouette)
		var fall := silhouette.create_tween().set_parallel()
		fall.tween_property(silhouette,"position",silhouette.position+Vector2(facing*37,8),0.25)
		fall.tween_property(silhouette,"rotation",facing*0.27,0.25)
		fall.tween_property(silhouette,"modulate:a",0.0,0.25)
		fall.chain().tween_callback(silhouette.queue_free)
	else:
		sprite.self_modulate = Color("#ffab79")
		sprite.create_tween().tween_property(sprite,"self_modulate",Color.WHITE,0.2)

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
