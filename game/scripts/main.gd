extends Node3D
## Joins the Sim, the World and the HUD, and turns mouse input into tending.

var world: World
var hud: Hud
var sim: Sim
var _down := Vector2.ZERO
var _dragging := false
var _pressed := false
var _tick := 0.0
var _idle := 40.0


func _ready() -> void:
	sim = Game.sim
	if Game.args.has("shot"):
		_stage()
	world = World.new()
	add_child(world)
	world.set_quality(int(Game.settings.quality) if not Game.args.has("quality") else int(Game.args.quality))
	world.tree.set_rings(sim.s.rings, true)
	world.set_season(sim.season(), true)
	world.set_thaw(sim.thaw_radius(), true)
	world.tree.advance(0.05, 0.0)
	world.snap_cam()
	world.fruit_caught.connect(_on_caught)
	hud = Hud.new()
	add_child(hud)
	hud.setup(world)
	sim.event.connect(_on_event)
	Game.sfx.season = sim.season()
	if not Game.report.is_empty():
		hud.show_report(Game.report)
		Game.report = {}
	if Game.args.has("shot"):
		_shoot()
	elif Game.args.has("test") and ResourceLoader.exists("res://tests/smoke.gd"):
		add_child(load("res://tests/smoke.gd").new())


func _process(dt: float) -> void:
	dt = minf(dt, 0.25)
	for id in Sim.LIMBS:
		world.tree.set_frost(id, float(sim.s.frost[id]))
		world.tree.set_bud(id, sim.bud_open(id) and int(sim.s.rings[id]) == 0)
	world.set_thaw(sim.thaw_radius())
	world.tree.spin = 2.2 if sim.oiled_left() > 0.0 else (1.6 if sim.speed() > 1.0 else 1.0)
	world.pim.scarf.visible = sim.s.scarf
	world.advance(dt)
	hud.advance(dt)
	if sim.has_fx("auto_catch"):
		for i in range(world.falling.size() - 1, -1, -1):
			if world.falling[i].age > 1.6:
				world.catch_at(i)
	_tick += dt
	if _tick >= 1.0:
		_tick = fmod(_tick, 1.0)
		Game.sfx.play("tick", 0.10, randf_range(0.95, 1.05))
	_idle -= dt
	if _idle <= 0.0:
		_idle = randf_range(50.0, 100.0)
		if not hud.lesson.visible and not hud._arriving:
			hud.say(Game.text.pim_idle.pick_random(), 4.5)


func _unhandled_input(e: InputEvent) -> void:
	if hud.blocks_world() or hud._arriving:
		return
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				world.zoom_by(0.93)
			MOUSE_BUTTON_WHEEL_DOWN:
				world.zoom_by(1.075)
			MOUSE_BUTTON_LEFT:
				if e.pressed:
					_pressed = true
					_dragging = false
					_down = e.position
				else:
					if _pressed and not _dragging:
						_click(e.position)
					_pressed = false
	elif e is InputEventMouseMotion:
		if _pressed:
			if _dragging or e.position.distance_to(_down) > 7.0:
				_dragging = true
				world.drag(e.relative)
		else:
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if _pick(e.position) != "" else Input.CURSOR_ARROW)


func _hits(at: Vector3, r: float, mouse: Vector2, slack := 8.0) -> float:
	if world.cam.is_position_behind(at):
		return INF
	var d := world.cam.unproject_position(at).distance_to(mouse)
	return d if d < hud._pixel_radius(at, r) + slack else INF


func _pick(mouse: Vector2) -> String:
	for i in world.falling.size():
		if _hits(world.falling[i].node.global_position, 0.2, mouse, 18.0) < INF:
			return "fruit:%d" % i
	var best := INF
	var found := ""
	for id: String in sim.bal.branch_order:
		if id != "trunk" and not sim.bud_open(id):
			continue
		var d := _hits(world.tree.gear_pos(id), world.tree.gear_radius(id), mouse)
		if d < best:
			best = d
			found = id
	if found != "":
		return found
	if _hits(world.pim.global_position, 0.4, mouse) < INF:
		return "pim"
	if _hits(world.hatch_pos, 0.8, mouse, 0.0) < INF:
		return "hatch"
	return ""


func _click(mouse: Vector2) -> void:
	var hit := _pick(mouse)
	if hit.begins_with("fruit:"):
		world.catch_at(int(hit.trim_prefix("fruit:")))
	elif hit == "trunk":
		var at := world.tree.gear_pos("trunk")
		hud.float_text(at, "+" + Sim.fmt(sim.tend()))
		world.tree.pulse("trunk")
		world.sparks(at)
		Game.sfx.play("wind", 0.5, randf_range(0.95, 1.1))
		if hud.selected != "trunk":
			hud.select("trunk")
	elif hit == "pim":
		hud.say(Game.text.pim_idle.pick_random(), 4.0)
		Game.sfx.note(24, 0.2)
	elif hit == "hatch":
		sim.click_hatch()
		Game.sfx.play("thud", 0.8)
	elif hit != "":
		if float(sim.s.frost[hit]) > 0.1:
			sim.brush(hit)
		hud.select(hit)
	else:
		hud.select("")


func _on_caught(golden: bool, at: Vector3) -> void:
	var n := sim.catch_fruit(golden)
	hud.float_text(at, "+%s Fruit" % Sim.fmt(n), Color(1.0, 0.75, 0.4))
	Game.sfx.note(19 if golden else 12, 0.3)


func _on_event(kind: String, d: Dictionary) -> void:
	if kind in ["grow", "pruned", "trait"]:
		world.tree.set_rings(sim.s.rings)
	if sim.away:
		return
	match kind:
		"grow":
			world.tree.pulse(d.branch)
			world.sparks(world.tree.gear_pos(d.branch))
			Game.sfx.play("thud", 0.5, 1.2)
			Game.sfx.note(12 if d.bonus or d.first else 7, 0.25)
			if d.first:
				world.pim.cheer()
				hud.select(d.branch)
		"fitting":
			world.tree.pulse(d.branch)
			world.sparks(world.tree.gear_pos(d.branch))
			Game.sfx.tune([7, 12, 19], 0.08, 0.3)
		"oiled":
			Game.sfx.play("brush", 0.6, 0.7)
			world.tree.pulse("trunk")
		"brushed":
			Game.sfx.play("brush", 0.8)
			world.sparks(world.tree.gear_pos(d.branch), Color(0.7, 0.9, 1.0))
		"drop":
			world.drop_fruit(d.golden)
		"season":
			world.set_season(d.season)
			Game.sfx.season = d.season
			Game.sfx.tune([0, 7, 12], 0.2, 0.25)
		"pruned":
			Game.sfx.play("thud", 1.0, 0.7)
			for i in 5:
				world.sparks(world.tree.canopy_point())
		"level":
			world.pim.cheer()
		"thaw":
			Game.sfx.tune([0, 4, 7, 12, 16, 19, 24], 0.16, 0.35)


# --- Screenshots for checking the look -------------------------------------------------
# godot --path game -- --shot=out.png --season=autumn --rings=30,25,18,12 --card=refinery

func _stage() -> void:
	var a: Dictionary = Game.args
	var r: PackedStringArray = str(a.get("rings", "30,25,18,12")).split(",")
	for i in 4:
		sim.s.rings[sim.bal.branch_order[i]] = int(r[i])
	sim.s.season = int(a.get("season", "2")) if str(a.get("season", "2")).is_valid_int() else sim.bal.seasons.find(a.season)
	sim.s.season_t = float(a.get("at", "60"))
	for y: String in Sim.YIELDS:
		var n := float(a.get("have", "48200"))
		sim.s["yield"][y] = n
		sim.s.total[y] = n
	sim.s.warmth = float(a.get("warmth", "9500"))
	sim.s.level = 6
	sim.s.craft = 60.0
	sim.s.jewels = 3
	sim.s.skills = {"torque": 2, "fruit": 1, "dilation": 1}
	sim.s.chime = int(a.get("chime", "12"))
	sim.s.pages = ["note", "summer"]
	sim.s.read = {"note": 1, "summer": 1}
	sim.s.roots = {"marrow": 5}
	sim.s.boxes.tin = 2
	sim.s.boxes_got = 2
	sim.s.items = {"season_key": 1, "minor_dilation": 1, "oil_tonic": 2}
	sim.s.thaw = 1
	if not a.has("lessons"):
		for l: Dictionary in Game.text.lessons:
			sim.s.lessons.append(l.id)
	if a.has("frost"):
		for i in 3:
			sim.s.frost[Sim.LIMBS[i]] = float(str(a.frost).split(",")[i])
	if a.has("fresh"):
		sim.s = sim.fresh_state()
	if not a.has("arrive"):
		sim.s.lessons_mode = "teach"
		sim.sign_ledger(a.get("name", "Rowan"), a.get("identity", "Non-binary"), a.get("pronoun", "they"), a.get("tempo", "true_seasons"))
	sim.recalc()


func _shoot() -> void:
	var a: Dictionary = Game.args
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(1600, 900)
	if a.has("yaw"):
		world.yaw = float(a.yaw)
	if a.has("zoom"):
		world._zoom_goal = float(a.zoom)
	if a.has("pitch"):
		world._pitch_goal = float(a.pitch)
	if a.has("nohud"):
		hud.visible = false
	await get_tree().create_timer(1.0).timeout
	if a.has("card"):
		hud.select(a.card)
	if a.has("panel"):
		hud.toggle_panel(a.panel)
	if a.has("page"):
		hud.show_page(a.page)
	match a.get("arrive", ""):
		"name", "tempo":
			hud.close_modal()
			world.at_desk = true
			hud._draft = {"name": a.get("name", "Rowan"), "identity": a.get("identity", "Female"), "pronoun": "they", "tempo": a.get("tempo", "true_seasons")}
			hud._ledger_name() if a.arrive == "name" else hud._ledger_tempo()
		"ask":
			hud.close_modal()
			sim.sign_ledger(a.get("name", "Rowan"), a.get("identity", "Female"))
			hud._ask_lessons()
			for i in 3:
				hud._next_line()
	if a.has("talk"):
		for l: Dictionary in Game.text.lessons:
			if l.id == a.talk:
				hud.start_talk(l)
		for i in int(a.get("line", "0")) * 2:
			hud._next_line()
	if a.has("drop"):
		for i in 4:
			world.drop_fruit(i == 0)
	await get_tree().create_timer(float(a.get("wait", "2.0"))).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a.shot)
	print("fps ", Engine.get_frames_per_second(), "  primitives ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
