extends Node
## Drives the real game with real mouse events and checks what happens.
## Run: godot --path game -- --test            (nothing is saved)

var main: Node
var fails := 0
var shots := ""


func check(what: String, ok: bool) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	fails += 0 if ok else 1


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func click(at: Vector2) -> void:
	# Window pixels, so the stretch transform is exercised too.
	var p := get_viewport().get_screen_transform() * at
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		e.global_position = p
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame


func press(b: Control) -> void:
	await click(b.get_global_rect().get_center())


func find(text: String, root: Node) -> Button:
	for b: Button in root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text.begins_with(text):
			return b
	return null


func shot(n: String) -> void:
	if shots == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, n])


func _ready() -> void:
	main = get_parent()
	shots = Game.args.get("test", "1")
	if shots == "1":
		shots = ""
	_run()


func _run() -> void:
	var sim: Sim = Game.sim
	var hud: Hud = main.hud
	var world: World = main.world
	await wait(1.5)
	check("Pim's first lesson shows", hud.lesson.visible)
	for i in 8:
		if hud.lesson.visible:
			await press(hud.lesson_more)
	check("lesson can be read through", not hud.lesson.visible)
	for i in 12:
		await click(world.cam.unproject_position(world.tree.gear_pos("trunk")))
	check("clicking the mainspring tends (%d)" % sim.s.tends, int(sim.s.tends) == 12)
	check("trunk card opens", hud.card.visible and hud.selected == "trunk")
	await wait(0.4)
	await shot("1-card")
	sim.gain("gears", 500.0)
	await wait(0.4)
	await press(find("Grow", hud.card))
	check("Grow button adds a Ring", int(sim.s.rings.trunk) == 2)
	await press(find("x1", hud.card))
	await press(find("Graft on 10", hud.card)) if find("Graft on 10", hud.card) else null
	await click(world.cam.unproject_position(world.tree.gear_pos("sap_tap")))
	check("bud opens the Sap Tap card", hud.selected == "sap_tap")
	hud.amount = 1
	sim.gain("gears", 2000.0)
	await wait(0.4)
	await press(find("Grow", hud.card))
	check("Sap Tap grows from its bud", int(sim.s.rings.sap_tap) == 1)
	await wait(1.5)
	await shot("2-sapling")
	# Jump ahead to a tree that is ready to prune.
	for b: String in sim.bal.branch_order:
		sim.s.rings[b] = {"trunk": 36, "sap_tap": 24, "refinery": 14, "bloom": 8}[b]
	world.tree.set_rings(sim.s.rings)
	for y: String in Sim.YIELDS:
		sim.gain(y, 4000.0)
	var guard := 0
	while (hud.lesson.visible or hud.veil.visible or not hud._queue.is_empty()) and guard < 120:
		guard += 1
		if hud.lesson.visible:
			await press(hud.lesson_more)
		elif hud.veil.visible:
			await press(find("", hud.modal))
		await wait(0.1)
	check("all waiting lessons and pages clear (%d steps)" % guard, guard < 120)
	for id: String in hud.medals:
		check("medallion shows: " + id, hud.medals[id].b.visible)
		await press(hud.medals[id].b)
		await wait(0.5)
		check("panel opens: " + id, hud.panel_open == id)
		await shot("3-" + id)
		if id == "workbench":
			await press(find("25 Blossoms", hud.panel))
			check("Schematic drawn", "self_winder" in sim.s.schematics)
		if id == "movement":
			var before := int(sim.s.jewels)
			await press(hud.panel_body.find_children("*", "Button", true, false)[0])
			check("Jewel set", before > 0 and int(sim.s.jewels) == before - 1)
		if id == "satchel":
			await press(find("Wind", hud.panel))
			await wait(1.4)
			await shot("4-box")
			await press(find("Lovely", hud.modal))
			check("Music Box closes", not hud.veil.visible)
	hud.toggle_panel("")
	sim.s.season_t = sim.season_len() - 0.2
	await wait(0.6)
	check("season turns and the world follows", sim.season() == "summer" and world.goal == World.LOOKS.summer)
	sim.s.season = 1
	sim.s.season_t = sim.season_len() - 0.1
	await wait(4.0)
	world.drop_fruit(true)
	await wait(0.5)
	var fruit: float = sim.s.total.fruit
	await click(world.cam.unproject_position(world.falling[-1].node.global_position))
	check("falling Fruit can be caught", sim.s.total.fruit > fruit)
	await shot("5-autumn")
	sim.s.season = 3
	sim.s.season_t = 5.0
	sim.s.frost.refinery = 1.0
	sim.event.emit("season", {"season": "winter"})
	await wait(1.0)
	check("frozen branch makes nothing", sim.out_rate.refinery == 0.0)
	await click(world.cam.unproject_position(world.tree.gear_pos("refinery")))
	check("clicking brushes frost away", sim.s.frost.refinery < 0.1)
	await wait(0.5)
	while hud.lesson.visible or hud.veil.visible:
		if hud.lesson.visible:
			await press(hud.lesson_more)
		else:
			await press(find("", hud.modal))
		await wait(0.6)
	await press(hud.medals.shears.b)
	await wait(0.6)
	await press(find("Prune the tree", hud.panel))
	await wait(0.2)
	await press(find("Prune the tree", hud.modal))
	await wait(1.0)
	check("Pruning resets Rings and gives Grafts", int(sim.s.prunes) == 1 and int(sim.s.rings.trunk) == 1 and int(sim.s.grafts) > 0)
	check("three Graft traits offered", sim.s.offer.size() == 3 and hud.panel_open == "shears")
	await shot("6-traits")
	var t := sim.trait_by(sim.s.offer[0])
	sim.take_trait(t.id)
	check("Graft trait taken", t.id in sim.s.traits)
	# Save, load and the Long Tick, on a separate path in memory.
	sim.s.saved_at = Time.get_unix_time_from_system() - 3600.0
	var copy: Dictionary = JSON.parse_string(JSON.stringify(sim.s))
	Game.start(copy)
	check("loading keeps the orchard", int(Game.sim.s.prunes) == 1 and t.id in Game.sim.s.traits)
	check("an hour away makes Gears", Game.report.made.gears > 1000.0)
	hud.toggle_panel("")
	hud.show_report(Game.report)
	await wait(0.4)
	await shot("7-report")
	Game._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	check("quiet mode in the background", Engine.max_fps <= 10)
	Game._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check("full speed in front", Engine.max_fps == int(Game.settings.fps))
	print("RESULT: ", "all good" if fails == 0 else "%d failed" % fails)
	get_tree().quit(fails)
