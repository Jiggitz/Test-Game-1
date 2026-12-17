extends SceneTree
## Pacing test: an automatic keeper plays Act I and prints when things happen.
## Run: godot --headless --path game -s tests/bot.gd

const SimScript := preload("res://scripts/sim.gd")


## The skills a keen player takes first: Torque, winding, then the Thaw.
const SKILL_PLAN: Array[String] = ["torque", "tend", "ratchet", "escapement", "warmth", "balance_wheel", "ember_sap", "pendulum"]

func _init() -> void:
	for seed_n in 2:
		_run(seed_n + 1)
	for id in ["sunday_garden", "light_frost", "hard_winter"]:
		_run(1, id)
	_check_save()
	quit()


func _run(seed_n: int, tempo := "true_seasons") -> void:
	var bal: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	var text: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/text.json"))
	var sim = SimScript.new(bal)
	sim.rng.seed = seed_n
	sim.sign_ledger("Bot", "Other", "they", tempo)
	sim.begin_lessons("teach")
	var short := tempo != "true_seasons"
	print("\n=== keeper %d, %s replies, %s ===" % [seed_n, "warm" if seed_n == 1 else "guarded", sim.tp.name])
	var log_it := func(what: String) -> void:
		print("%6.1f min  %s" % [sim.s.time / 60.0, what])
	var on_event := func(kind: String, d: Dictionary) -> void:
		if kind == "learned":
			log_it.call("Lesson learned: %s" % d.name)
		elif kind == "trinket":
			log_it.call(d.name)
		elif kind == "chime" and not short:
			log_it.call("Chime: " + d.text)
		elif kind == "pruned":
			log_it.call("PRUNED for %d Grafts" % d.grafts)
		elif kind == "thaw":
			log_it.call("THAW ring %d" % d.ring)
		elif kind == "favor":
			log_it.call("Favor done: " + d.name)
		elif kind == "roots":
			log_it.call("Roots with %s: %d, tier %d" % [d.who, sim.s.roots[d.who], d.tier])
		elif kind == "drop" and sim.rng.randf() < 0.6:
			sim.catch_fruit(d.golden)
	sim.event.connect(on_event)
	var t := 0.0
	var think := 0.0
	while t < 2.5 * 3600.0:
		sim.tick(0.25)
		t += 0.25
		think += 0.25
		if think < 1.5:
			continue
		think = 0.0
		for i in (4 if t < 300.0 else 1):
			sim.tend()
		for b in sim.LIMBS:
			if sim.s.frost[b] > 0.5:
				sim.brush(b)
		_spend(sim)
		for id in sim.s.pages:
			sim.s.read[id] = 1
		for l in text.lessons:
			if l.has("replies") and sim.stat_of(l.stat) >= float(l.target):
				var open: Array = l.replies.filter(sim.fits)
				sim.answer(l.id, open[0] if seed_n == 1 else open[-1])
		if sim.can_prune() and (sim.grafts_pending() >= sim.prune_min() + (0 if sim.s.prunes == 0 else 2)):
			if not short:
				print("         rings ", sim.s.rings, "  fruit ", sim.fmt(sim.s.made.fruit))
			sim.prune()
			for id in sim.s.offer.duplicate():
				sim.take_trait(id)
	print("end: ", sim.s.rings, " yield ", sim.s["yield"], " level ", sim.s.level, " warmth ", sim.s.warmth, " pending ", sim.grafts_pending())


func _spend(sim) -> void:
	for tier in sim.s.boxes:
		while int(sim.s.boxes[tier]) > 0:
			sim.wind_box(tier)
	# A keen player saves Jewels for the skills that make things, in this order, and
	# only then spreads out. Skills that are full or not open yet are passed over.
	for id: String in SKILL_PLAN + sim.bal.skills.map(func(k: Dictionary) -> String: return k.id):
		var k: Dictionary = sim.skill(id)
		if int(sim.s.skills.get(id, 0)) >= int(k.ranks) or not sim.skill_open(id):
			continue
		if not sim.set_jewel(id):
			break
	if sim.s.oilings == 0:
		sim.oil_gears()
	for b in sim.bal.branch_order:
		sim.add_fitting(b)
	if sim.season() != "autumn":
		for f in sim.bal.schematics:
			sim.draw_schematic(f.id)
	# Feed the slowest link first, keep the Trunk roughly level with the rest.
	var order: Array = ["bloom", "refinery", "sap_tap", "trunk"]
	if sim.starved.bloom == "gears":
		order = ["trunk"]
	elif sim.starved.refinery == "sap":
		order = ["sap_tap", "trunk"]
	elif sim.starved.bloom == "oil":
		order = ["refinery", "sap_tap", "trunk"]
	for b in order:
		if sim.bud_open(b):
			sim.grow(b)


func _check_save() -> void:
	var bal: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	var a = SimScript.new(bal)
	a.begin_lessons("teach")
	for i in 4000:
		a.tick(0.5)
		a.tend()
		_spend(a)
	var b = SimScript.new(bal, JSON.parse_string(JSON.stringify(a.s)))
	a.tick(1.0)
	b.tick(1.0)
	var same: bool = JSON.stringify(a.s.rings) == JSON.stringify(b.s.rings).replace(".0", "") and absf(a.s["yield"].gears - b.s["yield"].gears) < 1.0
	print("\nsave round trip ok: ", same)
	var t0 := Time.get_ticks_msec()
	var r: Dictionary = b.long_tick(8.0 * 3600.0)
	print("Long Tick of 8 hours took %d ms, made " % (Time.get_ticks_msec() - t0), r.made)
