class_name PimBody
extends Node3D
## Pim's small 3D body: perches on the planter rim, fidgets, hops along it.

const RIM_R := 1.42
const RIM_Y := 1.12

var angle := 2.25            ## where on the rim Pim stands
var _from := 2.25
var _to := 2.25
var _hop := 1.0
var _wait := 4.0
var _t := 0.0
var _cheer := 0.0
var _head: Node3D
var _key: Node3D
var _wings: Array[Node3D] = []
var _tail: Node3D
var _body: Node3D
var scarf: Node3D            ## the reward for reading a first journal page


func _ready() -> void:
	var brass := ClockTree.metal(Color(0.92, 0.70, 0.30), 0.22, 0.3, 4.0)
	var copper := ClockTree.metal(Color(0.80, 0.36, 0.18), 0.3, 0.45, 4.0)
	var dark := ClockTree.metal(Color(0.30, 0.20, 0.12), 0.45, 0.3, 4.0)
	var cream := StandardMaterial3D.new()
	cream.albedo_color = Color(0.86, 0.70, 0.48)
	cream.roughness = 0.8
	_body = Node3D.new()
	add_child(_body)

	var ball := SphereMesh.new()
	ball.radius = 0.3
	ball.height = 0.6
	var chest := _part(_body, ball, brass, Vector3.ZERO)
	chest.scale = Vector3(0.95, 1.0, 1.15)
	chest.rotation.x = 0.35
	# A window in the chest with a turning gear behind it.
	var ring := TorusMesh.new()
	ring.inner_radius = 0.125
	ring.outer_radius = 0.17
	var port := _part(_body, ring, brass, Vector3(0, -0.02, 0.31))
	port.rotation.x = PI / 2 - 0.12
	var g := _part(_body, Meshes.gear(0.12, 10, 0.03), copper, Vector3(0, -0.02, 0.325))
	g.name = "ChestGear"

	_head = Node3D.new()
	_head.position = Vector3(0, 0.33, 0.14)
	_body.add_child(_head)
	var skull := SphereMesh.new()
	skull.radius = 0.215
	skull.height = 0.42
	_part(_head, skull, copper, Vector3.ZERO)
	var cheek := _part(_head, skull, cream, Vector3(0, -0.055, 0.035))
	cheek.scale = Vector3(0.92, 0.78, 0.92)
	for s: float in [-1.0, 1.0]:
		var eye := SphereMesh.new()
		eye.radius = 0.07
		eye.height = 0.14
		var em := StandardMaterial3D.new()
		em.albedo_color = Color(0.03, 0.22, 0.22)
		em.emission_enabled = true
		em.emission = Color(0.12, 0.75, 0.66)
		em.emission_energy_multiplier = 0.9
		em.roughness = 0.05
		_part(_head, eye, em, Vector3(0.1 * s, 0.045, 0.165))
		var pupil := SphereMesh.new()
		pupil.radius = 0.038
		pupil.height = 0.076
		var pm := StandardMaterial3D.new()
		pm.albedo_color = Color(0.01, 0.03, 0.04)
		pm.roughness = 0.05
		_part(_head, pupil, pm, Vector3(0.108 * s, 0.047, 0.208))
		var lens := TorusMesh.new()
		lens.inner_radius = 0.066
		lens.outer_radius = 0.096
		var ln := _part(_head, lens, brass, Vector3(0.1 * s, 0.045, 0.185))
		ln.rotation = Vector3(PI / 2, 0.35 * s, 0, )
	var beak := _part(_head, Meshes.lathe([Vector2(0.055, 0), Vector2(0.04, 0.06), Vector2(0.0, 0.14)], 10), brass, Vector3(0, -0.03, 0.2))
	beak.rotation.x = PI / 2 + 0.2
	# Crest, wings and tail are the tree's own leaf shape in copper.
	var feather := Meshes.leaf()
	for k in 3:
		var c := _part(_head, feather, copper, Vector3(0, 0.17, -0.02 - k * 0.05))
		c.scale = Vector3.ONE * (0.5 - k * 0.08)
		c.rotation.x = -0.5 - k * 0.4
	for s: float in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(0.27 * s, 0.1, 0.02)
		_body.add_child(w)
		_wings.append(w)
		for k in 6:
			var f := _part(w, feather, copper if k % 2 == 0 else brass, Vector3(0.015 * s * (k % 3), 0.02 - 0.03 * k, -0.02 * k))
			f.scale = Vector3(1.0, 0.78 + 0.05 * k, 1.0)
			f.rotation = Vector3(-2.2 - 0.09 * k, 0.12 * s, 1.45 * s * 0.15)
	scarf = Node3D.new()
	scarf.position = Vector3(0, 0.2, 0.08)
	scarf.rotation.x = 0.2
	scarf.visible = false
	_body.add_child(scarf)
	var wrap_mesh := TorusMesh.new()
	wrap_mesh.inner_radius = 0.15
	wrap_mesh.outer_radius = 0.25
	var gold := ClockTree.metal(Color(1.0, 0.82, 0.38), 0.3, 0.2, 4.0)
	_part(scarf, wrap_mesh, gold, Vector3.ZERO).scale = Vector3(1.0, 1.1, 1.0)
	for k in 2:
		var end := BoxMesh.new()
		end.size = Vector3(0.09, 0.24 - 0.05 * k, 0.025)
		_part(scarf, end, gold, Vector3(0.12 + 0.07 * k, -0.11, 0.2 - 0.03 * k)).rotation = Vector3(-0.25, 0.3, 0.15 + 0.25 * k)
	_tail = Node3D.new()
	_tail.position = Vector3(0, -0.06, -0.28)
	_body.add_child(_tail)
	for k in 5:
		var f := _part(_tail, feather, copper if k % 2 == 0 else brass, Vector3.ZERO)
		f.scale = Vector3(1.0, 1.0, 1.0)
		f.rotation = Vector3(-1.85, 0, (k - 2) * 0.2)
	_key = Node3D.new()
	_key.position = Vector3(0, 0.16, -0.3)
	_key.rotation.x = -0.7
	_body.add_child(_key)
	var shaft := _part(_key, Meshes.lathe([Vector2(0.025, -0.22), Vector2(0.025, 0.02)], 8), brass, Vector3.ZERO)
	shaft.rotation.x = PI / 2
	var bow := TorusMesh.new()
	bow.inner_radius = 0.045
	bow.outer_radius = 0.085
	for s: float in [-1.0, 1.0]:
		var b := _part(_key, bow, brass, Vector3(0.085 * s, 0, -0.26))
		b.rotation.x = 0.0
	for s: float in [-1.0, 1.0]:
		var pts := [Vector3(0.1 * s, -0.22, 0.02), Vector3(0.11 * s, -0.33, 0.05), Vector3(0.1 * s, -0.43, 0.0)]
		_part(self, Meshes.tube(pts, 0.02, 6), dark, Vector3.ZERO)
		for toe: float in [-0.5, 0.0, 0.5]:
			_part(self, Meshes.tube([pts[2], pts[2] + Vector3(sin(toe) * 0.11, -0.01, cos(toe) * 0.12)], 0.014, 5), brass, Vector3.ZERO)
	scale = Vector3.ONE * 0.92
	_place(angle, 0.0)


func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	parent.add_child(n)
	return n


func cheer() -> void:
	_cheer = 1.6


func _place(a: float, lift: float) -> void:
	position = Vector3(cos(a) * RIM_R, RIM_Y + 0.4 + lift, sin(a) * RIM_R)


func advance(dt: float, look_at_pos: Vector3) -> void:
	_t += dt
	_cheer = maxf(0.0, _cheer - dt)
	if _hop >= 1.0:
		_wait -= dt
		if _wait <= 0.0 or (_cheer > 0.0 and fmod(_cheer, 0.4) < dt):
			_hop = 0.0
			_from = angle
			_to = angle
			if _cheer <= 0.0:
				_to = clampf(angle + [-0.28, 0.28].pick_random(), 1.75, 2.75)
				_wait = randf_range(2.5, 7.0)
	else:
		_hop = minf(1.0, _hop + dt * 3.2)
		angle = lerpf(_from, _to, smoothstep(0.0, 1.0, _hop))
	var lift := sin(_hop * PI) * (0.28 if _hop < 1.0 else 0.0)
	_place(angle, lift)
	var to := look_at_pos - global_position
	rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z) + sin(_t * 0.3) * 0.35, 1.0 - exp(-dt * 3.0))
	var squash := 1.0 + sin(_t * 2.2) * 0.012 - (0.1 * sin(_hop * TAU) if _hop < 1.0 else 0.0)
	_body.scale = Vector3(2.0 - squash, squash, 2.0 - squash)
	_head.rotation = Vector3(sin(_t * 0.9) * 0.08, sin(_t * 0.55) * 0.35, snappedf(sin(_t * 0.7), 0.5) * 0.22)
	_key.rotation.z += dt * (1.2 + _cheer * 6.0)
	_tail.rotation.x = sin(_t * 1.6) * 0.06 + lift * 0.8
	_body.get_node("ChestGear").rotation.z += dt * 1.5
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_wings[i].rotation.z = s * (lift * 3.2 + absf(sin(_t * 22.0)) * 0.6 * float(_cheer > 0.0 or _hop < 1.0))
