class_name OrchardView
extends Node
## Draws 0.0.1.06 in the glasshouse: the Graft Sapling in its copper pot beside the
## Brass Apple, its Graft Bud when one is ready, and a brass ring of joins around the
## pot. Rules live in orchard.gd; the Bench and the forks are in OrchardPanel and the
## branch card.

const GREEN := Color(0.50, 0.90, 0.62)
const BUD := Color(0.62, 1.0, 0.72)
const AT := Vector3(2.6, 0.0, -5.2)
const SIZE := 1.8

var sim: Sim
var world: World
var hud: Hud
var _root: Node3D
var _tree: Node3D
var _bud: MeshInstance3D
var _bud_light: OmniLight3D
var _leaves: Array[Node3D] = []
var _grown := -1
var _t := 0.0


func setup(s: Sim, w: World, h: Hud) -> void:
	sim = s
	world = w
	hud = h
	hud.orchard_view = self
	_root = Node3D.new()
	_root.position = AT
	_root.scale = Vector3(SIZE, SIZE, SIZE)
	world.add_child(_root)
	var copper := StandardMaterial3D.new()
	copper.albedo_color = Color(0.85, 0.52, 0.28)
	copper.metallic = 0.55
	copper.roughness = 0.35
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.86, 0.66, 0.30)
	brass.metallic = 0.85
	brass.roughness = 0.3
	var soil := StandardMaterial3D.new()
	soil.albedo_color = Color(0.10, 0.06, 0.035)
	soil.roughness = 1.0
	_add(Meshes.lathe([Vector2(0.30, 0), Vector2(0.36, 0.04), Vector2(0.40, 0.30), Vector2(0.46, 0.52), Vector2(0.50, 0.58), Vector2(0.46, 0.60)], 36), copper)
	_add(Meshes.lathe([Vector2(0.46, 0.55), Vector2(0.0, 0.57)], 28), soil)
	# A brass stake with a little tag: Pim's label, "for Ottilie".
	var st := Meshes.begin()
	Meshes.lathe_into(st, [Vector2(0.018, 0.4), Vector2(0.018, 1.35), Vector2(0.0, 1.38)], Transform3D(Basis.IDENTITY, Vector3(0.22, 0, 0.12)), 8)
	Meshes.box_into(st, Vector3(0.16, 0.09, 0.01), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.26, 1.2, 0.14)))
	_add(st.commit(), brass)
	_tree = Node3D.new()
	_tree.position = Vector3(0, 0.56, 0)
	_root.add_child(_tree)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.36, 0.22, 0.12)
	bark.metallic = 0.4
	bark.roughness = 0.5
	var wood := Meshes.begin()
	var tips: Array[Vector3] = []
	Meshes.tube_into(wood, [Vector3.ZERO, Vector3(0.02, 0.5, 0.0), Vector3(-0.03, 1.0, 0.02)], 0.05, 8)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		var from := Vector3(-0.02, 0.55 + 0.12 * k, 0.01)
		var to := from + Vector3(cos(a) * 0.38, 0.28, sin(a) * 0.38)
		Meshes.tube_into(wood, [from, (from + to) * 0.5 + Vector3(0, 0.05, 0), to], 0.025, 6)
		tips.append(to)
	tips.append(Vector3(-0.03, 1.05, 0.02))
	var wm := MeshInstance3D.new()
	wm.mesh = wood.commit()
	wm.material_override = bark
	_tree.add_child(wm)
	# Leaf clusters like the Brass Apple's, teal and young-gold, a few per twig.
	var leaf := Meshes.leaf()
	var mats: Array[StandardMaterial3D] = []
	for c: Color in [Color(0.36, 0.78, 0.62), Color(0.55, 0.85, 0.45), Color(0.92, 0.70, 0.30)]:
		var lm := StandardMaterial3D.new()
		lm.albedo_color = c
		lm.metallic = 0.25
		lm.roughness = 0.5
		lm.cull_mode = BaseMaterial3D.CULL_DISABLED
		mats.append(lm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1606
	for p in tips:
		var cl := Node3D.new()
		cl.position = p
		_tree.add_child(cl)
		for i in 9:
			var m := MeshInstance3D.new()
			m.mesh = leaf
			m.material_override = mats[0 if i % 3 != 2 else (1 if i % 2 == 0 else 2)]
			m.rotation = Vector3(rng.randf_range(-1.2, 1.2), rng.randf() * TAU, rng.randf_range(-1.2, 1.2))
			m.scale = Vector3.ONE * rng.randf_range(0.55, 0.8)
			cl.add_child(m)
		_leaves.append(cl)
	var bm := SphereMesh.new()
	bm.radius = 0.1
	bm.height = 0.22
	_bud = MeshInstance3D.new()
	_bud.mesh = bm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = BUD
	gm.emission_enabled = true
	gm.emission = BUD
	gm.emission_energy_multiplier = 1.3
	_bud.material_override = gm
	_bud.position = tips[4] + Vector3(0, 0.2, 0)
	_tree.add_child(_bud)
	_bud_light = OmniLight3D.new()
	_bud_light.light_color = BUD
	_bud_light.omni_range = 1.6
	_bud_light.light_energy = 1.4
	_bud.add_child(_bud_light)
	advance(0.0)


func _add(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	_root.add_child(m)
	return m


func advance(dt: float) -> void:
	_t += dt
	var orc := sim.orchard
	_root.visible = orc.planted()
	if not _root.visible:
		return
	# The Sapling fills out a little with every join at the Bench.
	var j := mini(int(orc.o.joins), 10)
	if j != _grown:
		_grown = j
		var k := 0.75 + 0.05 * j
		_tree.scale = Vector3(k, k, k)
		for i in _leaves.size():
			_leaves[i].visible = i < 3 + j / 2
	_tree.rotation.z = sin(_t * 0.7) * 0.02
	_bud.visible = bool(orc.o.bud_ready)
	if _bud.visible:
		var p := 1.0 + 0.15 * sin(_t * 3.0)
		_bud.scale = Vector3(p, p, p)


func bud_pos() -> Vector3:
	return _bud.global_position


func sapling_pos() -> Vector3:
	return _root.global_position + Vector3(0, 0.9 * SIZE, 0)


func _near(at: Vector3, mouse: Vector2, px: float) -> bool:
	if world.cam.is_position_behind(at):
		return false
	return world.cam.unproject_position(at).distance_to(mouse) < px


## What the mouse is over, or "".
func pick(mouse: Vector2) -> String:
	if not _root.visible:
		return ""
	if _bud.visible and _near(_bud.global_position, mouse, 30.0):
		return "bud"
	if _near(sapling_pos(), mouse, hud._pixel_radius(sapling_pos(), 0.6 * SIZE) + 10.0):
		return "sapling"
	return ""


func click(id: String) -> void:
	if id == "bud":
		var at := _bud.global_position
		var g := sim.orchard.pick_bud()
		if g > 0:
			world.sparks(at, BUD)
			hud.float_text(at, "+%d Graft" % g, BUD)
			Game.sfx.tune([0, 7, 12], 0.06, 0.35)
		if hud.panel_open == "orchard":
			hud._fill_panel()
	elif id == "sapling":
		hud.toggle_panel("orchard")


func _exit_tree() -> void:
	if is_instance_valid(_root):
		_root.queue_free()
