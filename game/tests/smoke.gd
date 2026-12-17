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


## Clicks through one step of whatever is being said or shown.
func step() -> void:
	var hud: Hud = main.hud
	if hud.lesson.visible and hud.reply_box.visible:
		await press(hud.reply_box.get_child(0))
	elif hud.lesson.visible and hud.lesson_more.visible:
		await press(hud.lesson_more)
	elif hud.veil.visible:
		await press(find("", hud.modal))


func talk(id: String) -> Dictionary:
	for l: Dictionary in Game.text.lessons:
		if l.id == id:
			return l
	return {}


## Clicks on to the replies, then picks one.
func reply_with(flag: String) -> void:
	var hud: Hud = main.hud
	for i in 20:
		if hud.reply_box.visible:
			break
		await press(hud.lesson_more)
	for i in hud._replies.size():
		if hud._replies[i].flag == flag:
			await press(hud.reply_box.get_child(i))
			return


func check_data() -> void:
	var missing: Array = []
	var flags: Array = []
	var wants: Array = []
	for l: Dictionary in Game.text.lessons:
		var lines: Array = l.lines + l.get("after", [])
		for r: Dictionary in l.get("replies", []):
			lines = lines + r.answer
			flags.append(r.flag)
			wants.append(r.get("if", ""))
		for n: Dictionary in lines:
			wants.append(n.get("if", ""))
			if not ResourceLoader.exists("res://art/portraits/%s/%s.png" % [n.get("who", l.who), n.get("mood", "none")]):
				missing.append(n.text)
	for id: String in Game.text.pages:
		if not ResourceLoader.exists("res://art/portraits/ottilie/%s.png" % Game.text.pages[id].get("mood", "none")):
			missing.append(id)
	check("every line and page has a mood that is drawn %s" % [missing], missing.is_empty())
	var unique := {}
	for f: String in flags:
		unique[f] = 1
	check("every reply has its own flag", unique.size() == flags.size())
	check("every remembered answer exists", wants.all(func(w: String) -> bool: return w == "" or w in flags or (w.begins_with("page:") and Game.text.pages.has(w.trim_prefix("page:")))))


## Moods, replies and Roots, each path on its own fresh Sim.
func check_roots() -> void:
	for pick: int in [0, 1, 2]:
		var a := Sim.new(Game.balance)
		a.s.thaw = 1
		var favor: Dictionary = a.bal.favors[0]
		check("Favor waits for Budding", not a.favor_open(favor))
		a.answer("marrow", talk("marrow").replies[pick])
		check("reply %d opens Budding and the Favor" % pick, a.roots_tier("marrow") == 1 and a.favor_open(favor))
		var had: int = a.s.roots.marrow
		a.answer("marrow", talk("marrow").replies[0])
		a.grow_roots("marrow", -5)
		check("an answer counts once and Roots never shrink", a.s.roots.marrow == had)
		a.s.season_oil = 4000.0
		a.tick(0.1)
		check("the second Favor follows the first", a.favor_open(a.bal.favors[1]) and a.s.favors.size() == 1)
		a.answer("marrow2", talk("marrow2").replies.filter(a.fits)[-1 if pick == 2 else 0])
		a.s.season_blossoms = 6000.0
		a.tick(0.1)
		check("reply path %d reaches Rooted (%d)" % [pick, a.s.roots.marrow], a.roots_tier("marrow") == 2)
		a.gain("blossoms", 5000.0)
		check("Rooted shares Marrow's Schematic", a.draw_schematic("brass_bees"))
		var b := Sim.new(Game.balance, JSON.parse_string(JSON.stringify(a.s)))
		check("Roots and answers survive a save", int(b.s.roots.marrow) == int(a.s.roots.marrow) and b.s.answers == a.s.answers and b.roots_tier("marrow") == 2 and b.fits({"if": talk("marrow").replies[pick].flag}))
	var fresh := Sim.new(Game.balance)
	fresh.gain("blossoms", 5000.0)
	check("strangers don't get the Schematic", not fresh.draw_schematic("brass_bees"))
	var old := fresh.fresh_state()
	for k: String in ["roots", "answers", "read", "season_blossoms"]:
		old.erase(k)
	old.v = 1
	old.thaw = 1
	old.lessons = ["hello", "marrow"]
	old.pages = ["note"]
	var moved := Sim.new(Game.balance, JSON.parse_string(JSON.stringify(old)))
	check("an older orchard that met Marrow keeps his Favor", moved.favor_open(moved.bal.favors[0]) and moved.s.read.has("note"))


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
	check_data()
	check_roots()
	await wait(1.5)
	check("Pim's first lesson shows", hud.lesson.visible)
	check("Pim starts out happy", hud.lesson_pic.texture == hud.face("pim", "happy"))
	await press(hud.lesson_more)
	if hud.lesson_text.text == Game.text.lessons[0].lines[0].text:
		await press(hud.lesson_more)
	check("the mood changes with the line", hud.lesson_pic.texture == hud.face("pim", "worried"))
	check("the old mood is fading out", hud.lesson_old.texture == hud.face("pim", "happy"))
	await wait(0.3)
	check("the crossfade finishes", hud.lesson_old.modulate.a == 0.0 and hud.lesson_pic.modulate.a == 1.0)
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
		await step()
		await wait(0.1)
	check("all waiting lessons and pages clear (%d steps)" % guard, guard < 120)
	# Talk to Marrow with the mouse, from his first words to his Favor.
	hud.toggle_panel("")
	sim.s.answers.erase("marrow")
	sim.s.answers.erase("marrow2")
	sim.s.roots = {}
	sim.s.favors = []
	sim.s.season_oil = 0.0
	sim.s.thaw = 1
	hud.start_talk(talk("marrow"))
	for i in 20:
		if not hud.reply_box.visible:
			await press(hud.lesson_more)
	check("Marrow offers three replies", hud.reply_box.get_child_count() == 3 and not hud.lesson_more.visible)
	check("replies fit on the screen", get_viewport().get_visible_rect().encloses(hud.lesson.get_global_rect()))
	await wait(0.1)
	check("the branch card keeps clear of the replies", not hud.card.visible or not hud.card.get_global_rect().intersects(hud.lesson.get_global_rect()))
	await shot("3-replies")
	await reply_with("marrow_joke")
	check("the reply is remembered and grows Roots", sim.s.answers.marrow == "marrow_joke" and int(sim.s.roots.marrow) == 3)
	check("Marrow answers in kind", hud.lesson_text.text == talk("marrow").replies[1].answer[0].text and hud.lesson_pic.texture == hud.face("marrow", "happy"))
	await wait(0.4)
	await shot("3-roots")
	guard = 0
	while (hud.lesson.visible or hud.veil.visible) and guard < 20:
		guard += 1
		await step()
	check("the talk ends and stays had", not hud.lesson.visible and "marrow" in sim.s.lessons)
	hud.start_talk(talk("marrow2"))
	var heard: Array = []
	for i in 20:
		if hud.reply_box.visible:
			break
		heard.append(hud.lesson_text.text)
		await press(hud.lesson_more)
	check("Marrow remembers the joke, and only that", talk("marrow2").lines[2].text in heard and not talk("marrow2").lines[1].text in heard)
	guard = 0
	while (hud.lesson.visible or hud.veil.visible or not hud._queue.is_empty()) and guard < 80:
		guard += 1
		await step()
		await wait(0.1)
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
		await step()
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
	# Frame rate, uncapped, with a talk on screen and the moods changing.
	hud.close_modal()
	hud.start_talk(talk("marrow"))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await wait(0.5)
	var f0 := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_msec()
	var worst := 0.0
	var last := Time.get_ticks_usec()
	while Time.get_ticks_msec() - t0 < 4000:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
		if (Time.get_ticks_msec() - t0) % 400 < 12:
			hud._set_face(hud.face("marrow", ["happy", "annoyed", "neutral"].pick_random()))
	var fps := (Engine.get_frames_drawn() - f0) * 1000.0 / (Time.get_ticks_msec() - t0)
	check("holds 60 frames per second (%.0f uncapped, slowest frame %.1f ms)" % [fps, worst], fps >= 60.0)
	print("RESULT: ", "all good" if fails == 0 else "%d failed" % fails)
	get_tree().quit(fails)
