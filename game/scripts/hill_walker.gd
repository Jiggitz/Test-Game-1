class_name HillWalker
extends Node3D
## Villager walks (0.0.1.07): once Marrow has come to the glasshouse, they stroll the
## hillside now and then, stop by the things you've set down, and say what they think.
## Click them on a stroll to say hello: a little Roots, once a stroll.

const EVERY := 150.0        ## seconds between strolls
const SPEED := 0.85         ## metres a second along the walk
const PAUSE := 3.2          ## seconds spent at each dressed spot

var sim: Sim
var world: World
var hud: Hud
var who := "marrow"
var walking := false
var greeted := false
var _wait := 20.0
var _row := 0
var _a := 0.0               ## angle along the walk
var _dir := -1.0
var _turned := false
var _pause := 0.0
var _seen: Dictionary = {}  ## spot indexes already remarked on this stroll
var _fade := 0.0
var _step := 0.0
var _body: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _say: Label3D
var _say_t := 0.0
var _mats: Array[StandardMaterial3D] = []
var _rng := RandomNumberGenerator.new()


func setup(s: Sim, w: World, h: Hud) -> void:
	sim = s
	world = w
	hud = h
	_rng.randomize()
	_build()
	visible = false
	world.add_child(self)


func arrived() -> bool:
	return "marrow" in sim.s.lessons


func _mat(c: Color, rough := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	_mats.append(m)
	return m


func _part(parent: Node3D, mesh: Mesh, mat: Material, at: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = at
	m.rotation = rot
	parent.add_child(m)
	return m


## Marrow the beekeeper: a straw hat with a gauze veil, a waxed olive coat, a honey-brass
## smoker at the belt, and a little lantern-glow of a bee or two about them.
func _build() -> void:
	_body = Node3D.new()
	add_child(_body)
	var coat := _mat(Color(0.42, 0.40, 0.22))
	var coat_hi := _mat(Color(0.52, 0.48, 0.28))
	var trousers := _mat(Color(0.28, 0.20, 0.13))
	var boots := _mat(Color(0.14, 0.09, 0.06), 0.6)
	var skin := _mat(Color(0.86, 0.66, 0.52), 0.7)
	var straw := _mat(Color(0.86, 0.74, 0.46))
	var band := _mat(Color(0.55, 0.20, 0.12))
	var veil := _mat(Color(0.95, 0.95, 0.90, 0.38), 0.95)
	veil.cull_mode = BaseMaterial3D.CULL_DISABLED
	var brass := _mat(Color(0.86, 0.64, 0.28), 0.35)
	brass.metallic = 0.85
	# Legs, hung from the hip so they can swing.
	for side: float in [-1.0, 1.0]:
		var hip := Node3D.new()
		hip.position = Vector3(side * 0.11, 0.86, 0)
		_body.add_child(hip)
		var leg := CapsuleMesh.new()
		leg.radius = 0.075
		leg.height = 0.82
		_part(hip, leg, trousers, Vector3(0, -0.41, 0))
		var boot := BoxMesh.new()
		boot.size = Vector3(0.14, 0.1, 0.26)
		_part(hip, boot, boots, Vector3(0, -0.82, 0.05))
		_legs.append(hip)
	# A long coat, flared at the hem, with a brass-buttoned front.
	var c := CylinderMesh.new()
	c.top_radius = 0.19
	c.bottom_radius = 0.30
	c.height = 0.78
	_part(_body, c, coat, Vector3(0, 1.08, 0))
	var chest := CylinderMesh.new()
	chest.top_radius = 0.17
	chest.bottom_radius = 0.2
	chest.height = 0.3
	_part(_body, chest, coat_hi, Vector3(0, 1.5, 0))
	var btn := SphereMesh.new()
	btn.radius = 0.022
	btn.height = 0.044
	for k in 4:
		_part(_body, btn, brass, Vector3(0, 1.58 - k * 0.15, 0.2 + k * 0.012))
	# The smoker at the hip.
	var sm := CylinderMesh.new()
	sm.top_radius = 0.05
	sm.bottom_radius = 0.06
	sm.height = 0.16
	_part(_body, sm, brass, Vector3(0.27, 1.0, 0.05))
	# Arms from the shoulder.
	for side: float in [-1.0, 1.0]:
		var sh := Node3D.new()
		sh.position = Vector3(side * 0.22, 1.6, 0)
		_body.add_child(sh)
		var arm := CapsuleMesh.new()
		arm.radius = 0.06
		arm.height = 0.62
		_part(sh, arm, coat, Vector3(0, -0.3, 0), Vector3(0, 0, side * 0.12))
		var hand := SphereMesh.new()
		hand.radius = 0.055
		hand.height = 0.11
		_part(sh, hand, skin, Vector3(side * 0.04, -0.62, 0))
		_arms.append(sh)
	# Head, hat and veil.
	var head := SphereMesh.new()
	head.radius = 0.13
	head.height = 0.27
	_part(_body, head, skin, Vector3(0, 1.82, 0))
	var brim := CylinderMesh.new()
	brim.top_radius = 0.34
	brim.bottom_radius = 0.34
	brim.height = 0.025
	_part(_body, brim, straw, Vector3(0, 1.93, 0))
	var crown := CylinderMesh.new()
	crown.top_radius = 0.13
	crown.bottom_radius = 0.15
	crown.height = 0.14
	_part(_body, crown, straw, Vector3(0, 2.0, 0))
	var bd := CylinderMesh.new()
	bd.top_radius = 0.152
	bd.bottom_radius = 0.152
	bd.height = 0.035
	_part(_body, bd, band, Vector3(0, 1.955, 0))
	var vl := CylinderMesh.new()
	vl.top_radius = 0.33
	vl.bottom_radius = 0.22
	vl.height = 0.34
	vl.cap_top = false
	vl.cap_bottom = false
	_part(_body, vl, veil, Vector3(0, 1.76, 0))
	# A couple of bees, glowing faintly, circling the hat.
	var bee := SphereMesh.new()
	bee.radius = 0.03
	bee.height = 0.05
	var bm := _mat(Color(1.0, 0.8, 0.25))
	bm.emission_enabled = true
	bm.emission = Color(1.0, 0.75, 0.2)
	bm.emission_energy_multiplier = 1.5
	for k in 2:
		var b := _part(_body, bee, bm, Vector3.ZERO)
		b.set_meta("bee", k)
	# What they say: a little line of warm text above the hat.
	_say = Label3D.new()
	_say.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_say.font_size = 64
	_say.pixel_size = 0.006
	_say.outline_size = 14
	_say.modulate = Color(1.0, 0.92, 0.72)
	_say.outline_modulate = Color(0.12, 0.07, 0.03, 0.9)
	_say.position = Vector3(0, 2.75, 0)
	_say.render_priority = 20
	_say.outline_render_priority = 19
	_say.no_depth_test = true
	_say.width = 900
	_say.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_say.visible = false
	add_child(_say)


func _pos() -> Vector3:
	var d: float = World.HILL_ROWS[_row] + 1.3
	var p := Hillside.at(d + 0.42, _a)
	p.y = World._slope_y(World.HILL_ROWS[_row]) + 0.08
	return p


## Begins a stroll: in by the stair end of a walk, along to the far end, and back.
func start() -> void:
	var rows := [0, 1, 2]
	_row = rows[_rng.randi() % rows.size()]
	_a = World.HILL_A + World.HILL_HALF_A - 0.02
	_dir = -1.0
	_turned = false
	_pause = 0.0
	_seen.clear()
	greeted = false
	walking = true
	_fade = 0.0
	visible = true


func line(key: String) -> String:
	var lines: Dictionary = Game.text.get("hill_walk", {}).get(who, {})
	var pool: Array = lines.get(key, [])
	return "" if pool.is_empty() else str(pool[_rng.randi() % pool.size()])


func say(s: String) -> void:
	if s == "":
		return
	_say.text = s
	_say.visible = true
	_say_t = 4.5


func advance(dt: float) -> void:
	if not arrived():
		visible = false
		return
	if not walking:
		_wait -= dt * (6.0 if world.hill_view else 1.0)
		if _wait <= 0.0:
			start()
		return
	var a0 := World.HILL_A - World.HILL_HALF_A + 0.02
	var a1 := World.HILL_A + World.HILL_HALF_A - 0.02
	var moving := _pause <= 0.0
	if moving:
		_a += _dir * dt * SPEED / (World.HILL_ROWS[_row] + 1.3)
		_step += dt * 7.0
		# Stop by anything set down on this walk.
		for k in 4:
			var i := _row * 4 + k
			var sa := World.HILL_A + (-0.405 + 0.27 * k)
			if not _seen.has(i) and absf(_a - sa) < 0.012:
				_seen[i] = true
				var kind: String = sim.orchard.o.dressing.get(str(i), "")
				if kind != "":
					_pause = PAUSE
					say(line(kind))
		if _a <= a0 and not _turned:
			_turned = true
			_dir = 1.0
			_seen.clear()
			if sim.orchard.o.dressing.is_empty():
				_pause = PAUSE
				say(line("bare"))
		elif _a >= a1 and _turned:
			walking = false
			_wait = EVERY * _rng.randf_range(0.8, 1.3)
	else:
		_pause -= dt
		_step = lerpf(_step, roundf(_step / PI) * PI, 1.0 - exp(-dt * 8.0))
	# Pose: along the walk, facing the way they go (or the thing they stopped for).
	var p := _pos()
	position = p
	var fwd := Hillside.at(1.0, _a + _dir * 0.01) - Hillside.at(1.0, _a)
	var look := fwd.normalized() if moving else -(p * Vector3(1, 0, 1)).normalized()
	_body.rotation.y = lerp_angle(_body.rotation.y, atan2(look.x, look.z), 1.0 - exp(-dt * 6.0))
	var sw := sin(_step) * (0.45 if moving else 0.0)
	_legs[0].rotation.x = sw
	_legs[1].rotation.x = -sw
	_arms[0].rotation.x = -sw * 0.7
	_arms[1].rotation.x = sw * 0.7
	_body.position.y = absf(cos(_step)) * 0.035 if moving else 0.0
	# Fade in at the stair, out at the end.
	_fade = move_toward(_fade, 1.0 if walking else 0.0, dt * 1.5)
	for m in _mats:
		var c := m.albedo_color
		var base_a: float = m.get_meta("a", c.a)
		m.set_meta("a", base_a)
		m.albedo_color = Color(c.r, c.g, c.b, base_a * _fade)
	visible = _fade > 0.01
	for b in _body.get_children():
		if b.has_meta("bee"):
			var k := float(b.get_meta("bee"))
			var t := Time.get_ticks_msec() / 1000.0 * (2.2 + k * 0.7) + k * 2.0
			(b as Node3D).position = Vector3(cos(t) * 0.42, 2.05 + 0.08 * sin(t * 3.0), sin(t) * 0.42)
	if _say_t > 0.0:
		_say_t -= dt
		_say.modulate.a = clampf(_say_t, 0.0, 1.0)
		_say.outline_modulate.a = clampf(_say_t, 0.0, 1.0) * 0.9
		if _say_t <= 0.0:
			_say.visible = false


func head_pos() -> Vector3:
	return global_position + Vector3(0, 1.8, 0)


## A hello on the walk: a little Roots, once a stroll.
func greet() -> void:
	if greeted:
		say(line("again"))
		return
	greeted = true
	sim.grow_roots(who, 1)
	say(line("hello"))
	hud.float_text(head_pos() + Vector3(0, 0.6, 0), "Roots +1 with Marrow", Color(0.6, 1.0, 0.75))
	Game.sfx.note(16, 0.14)
