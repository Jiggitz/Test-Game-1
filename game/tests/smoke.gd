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


func tempo_sim(id: String) -> Sim:
	var a := Sim.new(Game.balance)
	a.sign_ledger("Rowan", "Female", "they", id)
	return a


func check_names() -> void:
	var bad: Array = []
	for n: String in ["Rob", "Bo", "Mary-Jane", "O'Brien", "D\u2019Arcy", "Zo\u00eb", "\u0141ukasz 2", "Sixteen Letters!".left(15), "Hancock", "Cassandra", "Yoshito", "Nazir", "Titania", "Dick Grape"]:
		if Ledger.problem(n) != "":
			bad.append(n)
	check("good names are welcome %s" % [bad], bad.is_empty())
	bad = []
	for n: String in ["", " ", "A", " A ", "Seventeen Letters", "Rob{name}", "Rob!", "<b>Rob</b>", "Ro\nb!", "--", "''"]:
		if Ledger.problem(n) == "":
			bad.append(n)
	check("unfit names are turned away %s" % [bad], bad.is_empty())
	bad = []
	for n: String in ["shpx", "Fuvg", "o1gpu", "s h p x", "n55", "Ovt Gvgf"]:
		var plain := ""
		for i in n.length():
			var c := n.unicode_at(i)
			var base := 97 if c >= 97 and c <= 122 else (65 if c >= 65 and c <= 90 else 0)
			plain += char((c - base + 13) % 26 + base) if base > 0 else n[i]
		if not Ledger.problem(plain).begins_with("The ledger's ink"):
			bad.append(n)
	check("rude names get Pim's line %s" % [bad], bad.is_empty())
	check("every suggested name is allowed", Game.balance.size() > 0 and Ledger._data().pick.all(func(n: String) -> bool: return Ledger.problem(n) == "" and Ledger.pick(n) != n))
	var a := Sim.new(Game.balance)
	check("the Ledger can't be signed badly", not a.sign_ledger("x", "Female") and not a.sign_ledger("Rowan", "") and not a.sign_ledger("Rowan", "Other", "it") and not a.s.ledger.signed)


func check_words() -> void:
	var line := "{They} {is|are} here. {Theyre} {name}, {title}. Ask {them}; it's {their} tree, {theirs}, {lad}, {young}. {They} did it {themself}. {Theyve} come."
	var want := {
		"Male": "He is here. He's Rowan, Mister Rowan. Ask him; it's his tree, his, lad, young man. He did it himself. He's come.",
		"Female": "She is here. She's Rowan, Miss Rowan. Ask her; it's her tree, hers, lass, young woman. She did it herself. She's come.",
		"Non-binary": "They are here. They're Rowan, Rowan. Ask them; it's their tree, theirs, friend, young one. They did it themself. They've come.",
	}
	for id: String in want:
		check("words for %s" % id, Ledger.fill(line, {"name": "Rowan", "identity": id, "pronoun": "they"}) == want[id])
	for p: Array in [["he", "Male"], ["she", "Female"], ["they", "Non-binary"], ["", "Non-binary"]]:
		check("words for Other, %s" % p[0], Ledger.fill(line, {"name": "Rowan", "identity": "Other", "pronoun": p[0]}) == want[p[1]])
	# Every line in the game, for every identity.
	var lines: Array = []
	var gather := func(v: Variant, me: Callable) -> void:
		if v is Dictionary:
			for k in v:
				me.call(v[k], me)
		elif v is Array:
			for k in v:
				me.call(k, me)
		elif v is String:
			lines.append(v)
	gather.call(Game.text, gather)
	var left: Array = []
	for id: String in Ledger.IDENTITIES:
		for s: String in lines:
			var f := Ledger.fill(s, {"name": "Rowan", "identity": id, "pronoun": "she"})
			if f.contains("{") or f.contains("}") or f.contains("|"):
				left.append(s)
	check("every token in the text is filled, for every identity %s" % [left], left.is_empty())
	for id: String in Ledger.IDENTITIES:
		print("      %s: %s" % [id, Ledger.fill(talk("marrow3").lines[2].text, {"name": "Rowan", "identity": id, "pronoun": "they"})])


func check_tempos() -> void:
	var base := tempo_sim("true_seasons")
	var want := {"sunday_garden": [2.0, 0.6, 0.4, 1.0, 1.3, 2.0], "light_frost": [1.4, 0.8, 0.7, 0.9, 1.1, 1.5], "true_seasons": [1.0, 1.0, 1.0, 0.75, 1.0, 1.0], "hard_winter": [0.8, 1.25, 1.4, 0.6, 1.25, 1.0]}
	for id: String in want:
		var w: Array = want[id]
		var a := tempo_sim(id)
		var ok := is_equal_approx(a.potential("trunk"), base.potential("trunk") * w[0]) and is_equal_approx(a.tend_worth(), base.tend_worth() * w[0])
		check("%s: Yield x%s" % [id, w[0]], ok)
		ok = a.ring_cost("bloom").gears == ceilf(18000.0 * w[1]) and a.fitting_cost(a.bal.fittings[0]).gears == ceilf(400.0 * w[1]) and a.schematic_cost(a.bal.schematics[2]).blossoms == ceilf(140.0 * w[1])
		check("%s: Rings, Fittings and Schematics cost x%s" % [id, w[1]], ok)
		a.s.rings.sap_tap = 10
		a.s.season = 3
		a.s.season_t = 60.0
		a._tick_frost(10.0)
		ok = is_equal_approx(a.s.frost.sap_tap, 10.0 * w[2] / 75.0)
		for i in 60:
			a._tick_frost(10.0)
		check("%s: frost x%s%s" % [id, w[2], ", never a full freeze" if id == "sunday_garden" else ""], ok and a.frozen("sap_tap") == (id != "sunday_garden"))
		var b := tempo_sim(id)
		var full: float = tempo_sim(id).long_tick(3600.0).made.gears
		var kept: float = b.long_tick(3600.0, float(b.tp.offline)).made.gears
		check("%s: away keeps %d%% (%.2f)" % [id, w[3] * 100.0, kept / full], absf(kept / full - w[3]) < 0.01)
		var c: float = b.s.craft
		b.add_craft(10.0)
		check("%s: Craft x%s" % [id, w[4]], is_equal_approx(b.s.craft - c, 10.0 * w[4]))
		b.grow_roots("marrow", 4)
		check("%s: Roots x%s" % [id, w[5]], int(b.s.roots.marrow) == int(4 * w[5]))
	var lucky := tempo_sim("hard_winter")
	for i in 400:
		lucky.give_box("tin")
	check("Hard Winter finds finer boxes (%d in 400)" % lucky.s.boxes.copper, int(lucky.s.boxes.copper) > 60 and int(lucky.s.boxes.copper) < 140)
	var a := tempo_sim("light_frost")
	check("Tempo can't be raised while growing", not a.can_set_tempo("hard_winter") and not a.set_tempo("true_seasons") and a.s.tempo == "light_frost")
	check("signing again can't slip a raise in", a.sign_ledger("Rowan", "Male", "they", "hard_winter") and a.s.tempo == "light_frost")
	check("Tempo can be lowered any time", a.set_tempo("sunday_garden") and a.tp.id == "sunday_garden")
	a.begin_lessons("teach")
	a.s.made.fruit = 5000.0
	a.gain("gears", 1.0)
	check("Tempo can be raised at a Prune", a.prune() and a.set_tempo("hard_winter"))
	a.gain("gears", 5000.0)
	a.set_tempo("light_frost")
	a.grow("trunk")
	check("the first new Ring closes that again", not a.can_set_tempo("hard_winter"))


## What the lessons leave behind, for comparing the two ways in.
func gifts(a: Sim) -> Dictionary:
	return {"learned": a.s.learned.size(), "ring": a.s.free_ring, "choice": a.s.extra_choice, "scarf": a.s.scarf, "boxes": a.s.boxes, "brush": "frost_brush" in a.s.schematics, "star": a.s.trinkets, "torque": a.stat("torque")}


func check_lessons() -> void:
	var skip := Sim.new(Game.balance)
	var taught := Sim.new(Game.balance)
	var g0: float = skip.s.total.gears
	skip.begin_lessons("skip")
	check("skipping gives 50 Gears at once", skip.s.total.gears - g0 == 50.0)
	taught.begin_lessons("teach")
	taught._check_learned()
	check("teaching gives nothing before it is earned", taught.s.learned.is_empty())
	var steps := {"tends": 5, "seasons_seen": 4, "frost_max": 0.5, "prunes": 1}
	for k: String in steps:
		taught.s[k] = steps[k]
	taught.s.rings.trunk = 2
	taught.s.read.summer = 1
	taught._check_learned()
	taught._check_learned()
	check("taught and skipped end with the same gifts %s" % [gifts(skip)], gifts(taught) == gifts(skip) and taught.s.total.gears == skip.s.total.gears)
	check("Pim's Gold Star is +5% Torque", is_equal_approx(skip.stat("torque"), 1.05))
	skip.begin_lessons("skip")
	check("gifts come only once", skip.s.learned.size() == 6 and int(skip.s.free_ring) == 1 and skip.s.trinkets.size() == 1)
	check("the gifted Schematic doesn't ring the Chime", skip.stat_of("schematics") == 0.0)
	check("the Sap Tap's first Ring is free, once", skip.ring_cost("sap_tap").gears == 0.0 and skip.grow("sap_tap") and skip.ring_cost("sap_tap").gears > 300.0 and int(skip.s.free_ring) == 0)
	skip.s.made.fruit = 5000.0
	skip.prune()
	check("the first Prune offers a fourth trait, then three", skip.s.offer.size() == 4 and skip._roll_offer(3 + int(skip.s.extra_choice)).size() == 3)
	check("after skipping, only story lines play", skip.fits(talk("hatch")) and not skip.fits(talk("grow")) and talk("hello").lines.filter(skip.fits).size() == 1)


func check_ledger_save() -> void:
	var a := tempo_sim("hard_winter")
	a.sign_ledger("Ash O'Dell", "Other", "she")
	a.begin_lessons("skip")
	var b := Sim.new(Game.balance, JSON.parse_string(JSON.stringify(a.s)))
	check("the Ledger survives a save", b.s.ledger == a.s.ledger and Ledger.fill("{them}", b.s.ledger) == "her" and b.s.tempo == "hard_winter" and b.tp.id == "hard_winter" and b.s.lessons_mode == "skip" and b.s.learned == a.s.learned and JSON.stringify(gifts(b)).replace(".0", "") == JSON.stringify(gifts(a)).replace(".0", ""))
	for v: int in [1, 2]:
		var old := Sim.new(Game.balance).fresh_state()
		for k: String in ["ledger", "tempo", "fresh_cut", "lessons_mode", "learned", "trinkets", "gifted", "free_ring", "extra_choice", "scarf"]:
			old.erase(k)
		old.v = v
		old.pages = []
		old.read = {}
		old.rings.trunk = 12
		old.tends = 40
		old.prunes = 2
		old.lessons = ["hello", "grow"]
		old.schematics = ["frost_brush"]
		var m := Sim.new(Game.balance, JSON.parse_string(JSON.stringify(old)))
		check("a version %d orchard asks for the Ledger, and keeps growing" % v, not m.s.ledger.signed and m.begun() and int(m.s.rings.trunk) == 12 and m.tp.id == "true_seasons" and "note" in m.s.pages and m.s.read.has("note"))
		check("and may choose its Tempo once", m.sign_ledger("Rowan", "Male", "they", "hard_winter") and m.tp.id == "hard_winter")
		m.s.seasons_seen = 4
		m.s.frost_max = 0.5
		m._check_learned()
		check("with gifts for lessons already done", "tend" in m.s.learned and "prune" in m.s.learned and m.s.schematics.count("frost_brush") == 1 and m.s["yield"].blossoms == 313.0)


## The shorter ways in: --skip for a keeper who knows the way, --old=<save> for an
## orchard kept by an earlier version.
func arrive_short(old: bool) -> void:
	var sim: Sim = Game.sim
	var hud: Hud = main.hud
	var rings := int(sim.s.rings.trunk)
	for i in 30:
		if hud.modal.find_child("NameField", true, false) != null:
			break
		if hud.lesson.visible:
			if old and hud._talk.id == "again":
				old = false
				check("Pim asks an old keeper to sign", true)
			await press(hud.lesson_more)
		elif hud.veil.visible:
			await press(find("", hud.modal))
		await wait(0.3)
	await press(find("Pick one for me", hud.modal))
	await press(find("Male", hud.modal))
	await press(find("Turn the page", hud.modal))
	await wait(0.2)
	await press(find("Sign the Ledger", hud.modal))
	await wait(0.4)
	check("signed", sim.s.ledger.signed)
	if Game.args.has("old"):
		check("an old keeper isn't asked about lessons", not old and not hud._arriving and not hud.reply_box.visible and sim.s.lessons_mode == "teach")
		check("and the orchard is as it was", int(sim.s.rings.trunk) == rings and rings > 1)
		return
	for i in 10:
		if not hud.reply_box.visible:
			await press(hud.lesson_more)
	await reply_with("lessons_skip")
	for i in 6:
		if hud.lesson.visible:
			await press(hud.lesson_more)
	check("Pim hands over every present", hud.veil.visible and sim.s.learned.size() == 6)
	await wait(0.3)
	await shot("0-presents")
	await press(find("Thank you, Pim", hud.modal))
	await wait(0.6)
	check("the story still greets you by name", hud.lesson.visible and hud.lesson_text.text.begins_with("So, " + sim.s.ledger.name))
	var said := 0
	for i in 30:
		if hud.lesson.visible:
			said += 1
			await press(hud.lesson_more)
		await wait(0.1)
	check("and the lessons stay quiet (%d clicks)" % said, said <= 2 and "grow" in sim.s.lessons)
	check("Pim wears the scarf", main.world.pim.scarf.visible)
	await shot("0-skipped")


## Signs the Ledger with real clicks and real typing.
func arrive() -> void:
	var sim: Sim = Game.sim
	var hud: Hud = main.hud
	check("the note comes first, and the tree waits", hud.veil.visible and not hud.lesson.visible and sim.s.time == 0.0 and not sim.begun())
	check("the note doesn't know your name yet", hud.modal.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.begins_with("Apprentice,")))
	await press(find("Keep it", hud.modal))
	check("Pim wakes and speaks", hud.lesson.visible and hud.lesson_text.text.contains("I'm Pim"))
	for i in 12:
		if hud.lesson.visible:
			await press(hud.lesson_more)
	await wait(1.8)
	var field: LineEdit = hud.modal.find_child("NameField", true, false)
	var turn := find("Turn the page", hud.modal)
	check("the Ledger opens on a blank name", field != null and field.text == "" and turn.disabled)
	await press(find("Pick one for me", hud.modal))
	check("Pim picks a name (%s)" % field.text, Ledger.problem(field.text) == "")
	check("a name alone isn't enough to turn the page", turn.disabled)
	await press(find("Female", hud.modal))
	check("now the page turns", not turn.disabled)
	field.select_all()
	await press(field)
	field.select_all()
	for c: String in "Tamsin":
		for down: bool in [true, false]:
			var e := InputEventKey.new()
			e.keycode = OS.find_keycode_from_string(c.to_upper())
			e.unicode = c.unicode_at(0)
			e.pressed = down
			Input.parse_input_event(e)
		await get_tree().process_frame
	check("typing a name works (%s)" % field.text, field.text == "Tamsin")
	field.text = "Tam!"
	field.text_changed.emit(field.text)
	check("a bad name stops the page and says why", turn.disabled and hud.modal.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.begins_with("Just letters")))
	field.text = "Tamsin"
	field.text_changed.emit(field.text)
	await press(find("Other", hud.modal))
	await wait(0.1)
	check("Other asks which words to use", find("she / her", hud.modal) != null and hud._draft.pronoun == "they")
	await press(find("Female", hud.modal))
	await wait(0.1)
	check("and puts them away again", find("she / her", hud.modal) == null)
	await shot("0-name")
	await press(turn)
	await wait(0.2)
	check("True Seasons is the default", hud._draft.tempo == "true_seasons")
	await press(hud.modal.find_child("light_frost", true, false))
	check("a Tempo can be picked", hud._draft.tempo == "light_frost")
	await press(find("Turn back", hud.modal))
	await wait(0.2)
	check("turning back keeps the page", (hud.modal.find_child("NameField", true, false) as LineEdit).text == "Tamsin")
	await press(find("Turn the page", hud.modal))
	await wait(0.2)
	await press(hud.modal.find_child("true_seasons", true, false))
	await shot("0-tempo")
	check("the tree still waits", sim.s.time == 0.0)
	await press(find("Sign the Ledger", hud.modal))
	await wait(0.3)
	check("the Ledger is signed", sim.s.ledger == {"signed": true, "name": "Tamsin", "identity": "Female", "pronoun": "they"} and sim.s.tempo == "true_seasons")
	for i in 10:
		if not hud.reply_box.visible:
			await press(hud.lesson_more)
	check("Pim asks by name", hud.lesson_text.text.contains("Tamsin"))
	await shot("0-ask")
	await reply_with("lessons_teach")
	check("Teach me begins the lessons", sim.s.lessons_mode == "teach" and sim.s.learned.is_empty())
	for i in 4:
		if hud._arriving:
			await press(hud.lesson_more)
	await wait(0.6)
	check("Act I begins and the tree ticks", not hud._arriving and sim.s.time > 0.0 and hud.lesson.visible)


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
	check_names()
	check_words()
	check_tempos()
	check_lessons()
	check_ledger_save()
	await wait(1.5)
	if Game.args.has("skip") or Game.args.has("old"):
		await arrive_short(Game.args.has("old"))
		print("RESULT: ", "all good" if fails == 0 else "%d failed" % fails)
		get_tree().quit(fails)
		return
	await arrive()
	check("Pim starts out worried", hud.lesson_pic.texture == hud.face("pim", "worried"))
	await press(hud.lesson_more)
	if hud.lesson_text.text.begins_with("So, Tamsin"):
		await press(hud.lesson_more)
	check("the mood changes with the line", hud.lesson_pic.texture == hud.face("pim", "neutral"))
	check("the old mood is fading out", hud.lesson_old.texture == hud.face("pim", "worried"))
	await wait(0.3)
	check("the crossfade finishes", hud.lesson_old.modulate.a == 0.0 and hud.lesson_pic.modulate.a == 1.0)
	for i in 8:
		if hud.lesson.visible:
			await press(hud.lesson_more)
	check("lesson can be read through", not hud.lesson.visible)
	for i in 12:
		await click(world.cam.unproject_position(world.tree.gear_pos("trunk")))
	check("clicking the mainspring tends (%d)" % sim.s.tends, int(sim.s.tends) == 12)
	await wait(0.2)
	check("the first lesson pays its 50 Gears", "tend" in sim.s.learned and sim.s.total.gears > 60.0)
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
	check("Marrow answers in kind", hud.lesson_text.text == hud.tx(talk("marrow").replies[1].answer[0].text) and hud.lesson_pic.texture == hud.face("marrow", "happy"))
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
	check("Marrow remembers the joke, and only that", hud.tx(talk("marrow2").lines[2].text) in heard and not hud.tx(talk("marrow2").lines[1].text) in heard)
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
			var gold: int = sim.s.learned.size()
			hud.hear_again(talk("grow"))
			await wait(0.3)
			check("an old lesson can be heard again", hud.lesson.visible)
			for i in 6:
				if hud.lesson.visible:
					await press(hud.lesson_more)
			check("with no second gift", sim.s.learned.size() == gold)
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
	check("a fourth Graft trait at the first Prune", sim.s.offer.size() == 4 and hud.panel_open == "shears")
	await shot("6-traits")
	var t := sim.trait_by(sim.s.offer[0])
	sim.take_trait(t.id)
	check("Graft trait taken", t.id in sim.s.traits)
	# The Ledger, later: raise after the Prune, then change the name.
	await press(hud.medals.settings.b)
	await wait(0.6)
	await shot("6-ledger")
	await press(find("Raise", hud.panel))
	await wait(0.2)
	await press(find("Change it", hud.modal))
	await wait(0.3)
	check("the Ledger raises the Tempo after a Prune", sim.s.tempo == "hard_winter")
	await press(find("Change", hud.panel))
	await wait(0.2)
	await press(find("Non-binary", hud.modal))
	await press(find("Keep it", hud.modal))
	check("identity can change later", sim.s.ledger.identity == "Non-binary" and sim.s.ledger.name == "Tamsin" and not hud.veil.visible)
	sim.set_tempo("true_seasons")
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
