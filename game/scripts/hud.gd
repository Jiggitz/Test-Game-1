class_name Hud
extends CanvasLayer
## Everything drawn over the world: watch, Year dial, Yield ribbon, medallions,
## the pinned branch card, sliding panels, Pim's Lessons and notices.

const CREAM := Color(0.98, 0.93, 0.79)
const SOFT := Color(0.85, 0.77, 0.58)
const TEAL := Color(0.50, 0.88, 0.77)
const BRASS := Color(0.79, 0.63, 0.29)
const INK := Color(0.17, 0.10, 0.03)
const WARN := Color(0.95, 0.65, 0.45)

var world: World
var sim: Sim
var txt: Dictionary
var selected := ""
var amount := 1                 ## 1, 10 or -1 for "Grow all"
var panel_open := ""

var body_font: SystemFont
var bold_font: SystemFont
var title_font: SystemFont

var root: Control
var watch: Dial
var year: Dial
var chime_l: Label
var level_l: Label
var season_l: Label
var season_note: Label
var season_key: Button
var boosts_box: VBoxContainer
var res: Dictionary = {}
var medals: Dictionary = {}
var card: PanelContainer
var card_w: Dictionary = {}
var panel: PanelContainer
var panel_body: VBoxContainer
var panel_title: Label
var lesson: PanelContainer
var lesson_text: Label
var lesson_name: Label
var lesson_pic: TextureRect
var lesson_old: TextureRect     ## the last mood, fading out under the new one
var lesson_more: Button
var reply_box: VBoxContainer
var bark: PanelContainer
var bark_l: Label
var bark_t := 0.0
var toasts: VBoxContainer
var veil: ColorRect
var modal: PanelContainer
var modal_mid: CenterContainer

var _queue: Array = []          ## conversations waiting to be had
var _seen: Dictionary = {}      ## ids already queued this session
var _talk: Dictionary = {}      ## the conversation in the box now
var _lines: Array = []
var _replies: Array = []
var _fade: Tween
var _then := Callable()         ## what follows the conversation in the box
var _replay := false            ## an old lesson heard again: nothing is kept
var _arriving := false          ## the Ledger is still to be signed
var _draft: Dictionary = {}     ## the Ledger page being filled in
var _live: Array[Callable] = [] ## refreshers for whatever panel is open
var _live_card: Array[Callable] = []
var _slow := 0.0
var _type := 0.0
var _faces: Dictionary = {}


func setup(w: World) -> void:
	world = w
	sim = Game.sim
	txt = Game.text
	body_font = _font(400)
	bold_font = _font(700)
	title_font = SystemFont.new()
	title_font.font_names = PackedStringArray(["Cinzel", "Constantia", "Palatino Linotype", "Georgia", "serif"])
	title_font.font_weight = 700
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _theme()
	add_child(root)
	_build_watch()
	_build_year()
	_build_ribbon()
	_build_medals()
	_build_card()
	_build_panel()
	_build_bark()
	_build_lesson()
	_build_toasts()
	_build_modal()
	sim.event.connect(_on_event)
	for id: String in sim.s.pages:
		if not sim.s.read.has(id):
			_queue_page(id)
	_arriving = not (sim.s.ledger.signed and sim.begun())
	refresh()
	_arrive()


# --- Look -----------------------------------------------------------------------

func _font(weight: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Spectral", "Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
	f.font_weight = weight
	f.multichannel_signed_distance_field = false
	return f


static func box(bg: Color, border: Color, radius := 14, width := 2, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.7
	s.content_margin_bottom = pad * 0.7
	s.anti_aliasing = true
	return s


func plate(pad := 14, radius := 14) -> StyleBoxFlat:
	var s := box(Color(0.10, 0.062, 0.03, 0.90), BRASS, radius, 2, pad)
	s.shadow_color = Color(0, 0, 0, 0.4)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 5)
	return s


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font = body_font
	t.default_font_size = 17
	t.set_color("font_color", "Label", CREAM)
	t.set_stylebox("panel", "PanelContainer", plate())
	var norm := box(Color(0.88, 0.69, 0.32), Color(0.35, 0.23, 0.07), 9, 1, 14)
	var hov := box(Color(0.98, 0.83, 0.48), Color(0.35, 0.23, 0.07), 9, 1, 14)
	var prs := box(Color(0.72, 0.53, 0.20), Color(0.35, 0.23, 0.07), 9, 1, 14)
	var dis := box(Color(0.25, 0.18, 0.10, 0.9), Color(0.42, 0.32, 0.18), 9, 1, 14)
	t.set_stylebox("normal", "Button", norm)
	t.set_stylebox("hover", "Button", hov)
	t.set_stylebox("pressed", "Button", prs)
	t.set_stylebox("disabled", "Button", dis)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(0.70, 0.60, 0.43))
	t.set_font("font", "Button", bold_font)
	t.set_font_size("font_size", "Button", 16)
	t.set_stylebox("panel", "TooltipPanel", box(Color(0.10, 0.06, 0.03, 0.97), BRASS, 8, 1, 10))
	t.set_color("font_color", "TooltipLabel", CREAM)
	t.set_constant("separation", "VBoxContainer", 6)
	t.set_constant("separation", "HBoxContainer", 10)
	return t


func label(s: String, px := 17, col := CREAM, bold := false) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", col)
	if bold:
		l.add_theme_font_override("font", bold_font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func title(s: String, px := 22) -> Label:
	var l := label(s, px, Color(0.99, 0.90, 0.66))
	l.add_theme_font_override("font", title_font)
	return l


func para(s: String, width: float, px := 16, col := SOFT) -> Label:
	var l := label(s, px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	return l


func button(s: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = s
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(f)
	return b


func ghost(b: Button) -> Button:
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, box(Color(0.3, 0.2, 0.1, 0.9 if st == "hover" else 0.5), BRASS, 9, 1, 12))
	for c: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, CREAM)
	return b


func _pin(c: Control, preset: Control.LayoutPreset, off: Vector2) -> void:
	root.add_child(c)
	c.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if c.anchor_left == 1.0 else (Control.GROW_DIRECTION_BOTH if c.anchor_left == 0.5 else Control.GROW_DIRECTION_END)
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN if c.anchor_top == 1.0 else (Control.GROW_DIRECTION_BOTH if c.anchor_top == 0.5 else Control.GROW_DIRECTION_END)
	c.offset_left += off.x
	c.offset_right += off.x
	c.offset_top += off.y
	c.offset_bottom += off.y


## A bottom strip that keeps its content aligned as parts appear and vanish.
func _dock(c: Control, align: BoxContainer.AlignmentMode) -> void:
	var strip := HBoxContainer.new()
	strip.alignment = align
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(strip)
	strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	strip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	strip.offset_left = 20
	strip.offset_right = -20
	strip.offset_top = -18
	strip.offset_bottom = -18
	c.size_flags_vertical = Control.SIZE_SHRINK_END
	strip.add_child(c)


# --- Corners ----------------------------------------------------------------------

func _build_watch() -> void:
	var p := PanelContainer.new()
	var h := HBoxContainer.new()
	p.add_child(h)
	watch = Dial.new()
	watch.custom_minimum_size = Vector2(98, 104)
	h.add_child(watch)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	h.add_child(v)
	v.add_child(title("Next Chime", 20))
	chime_l = para("", 205, 16, SOFT)
	v.add_child(chime_l)
	level_l = label("", 16, CREAM, true)
	v.add_child(level_l)
	p.tooltip_text = "Ottilie's Pocket Watch. The hand shows your next Chime.\nThe teal ring is Craft toward your next Keeper Level."
	_pin(p, Control.PRESET_TOP_LEFT, Vector2(20, 18))
	boosts_box = VBoxContainer.new()
	boosts_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pin(boosts_box, Control.PRESET_TOP_LEFT, Vector2(30, 158))


func _build_year() -> void:
	var p := PanelContainer.new()
	var h := HBoxContainer.new()
	p.add_child(h)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	h.add_child(v)
	season_l = title("Spring", 20)
	season_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(season_l)
	season_note = para("", 190, 15, SOFT)
	season_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(season_note)
	season_key = button("Turn the Season Key", func() -> void: sim.use_item("season_key"))
	season_key.tooltip_text = "Winds the calendar on to the next season."
	v.add_child(season_key)
	year = Dial.new()
	year.mode = "year"
	year.custom_minimum_size = Vector2(86, 88)
	h.add_child(year)
	_pin(p, Control.PRESET_TOP_RIGHT, Vector2(-20, 18))


func _build_ribbon() -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", plate(8))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	for y: String in Sim.YIELDS:
		var cell := HBoxContainer.new()
		cell.custom_minimum_size.x = 122
		cell.add_theme_constant_override("separation", 8)
		var ic := Icon.make(y, 30)
		cell.add_child(ic)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -3)
		cell.add_child(v)
		var n := label("0", 21, CREAM, true)
		v.add_child(n)
		var r := label(txt.yield[y], 14, SOFT)
		v.add_child(r)
		h.add_child(cell)
		res[y] = {"cell": cell, "n": n, "r": r}
	_dock(p, BoxContainer.ALIGNMENT_CENTER)


func _build_medals() -> void:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for m: Array in [["shears", "Prune the tree"], ["workbench", "The Workbench"], ["movement", "The Movement"], ["satchel", "Pim's Satchel"], ["archive", "Wren's Archive"], ["settings", "The Apprentice's Ledger"]]:
		var id: String = m[0]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = m[1]
		b.custom_minimum_size = Vector2(60, 60)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, box(Color(0.20, 0.125, 0.06, 0.96) if st == "normal" else Color(0.36, 0.23, 0.10, 0.98), BRASS if st == "normal" else Color(1, 0.86, 0.52), 30, 2, 0))
		b.pressed.connect(func() -> void: toggle_panel(id))
		var ic := Icon.make(id, 30)
		ic.position = Vector2(15, 15)
		ic.size = Vector2(30, 30)
		b.add_child(ic)
		var badge := label("", 13, INK, true)
		badge.add_theme_stylebox_override("normal", box(Color(0.50, 0.90, 0.78), Color(0.1, 0.3, 0.25), 10, 1, 6))
		badge.position = Vector2(40, -8)
		badge.visible = false
		b.add_child(badge)
		h.add_child(b)
		medals[id] = {"b": b, "badge": badge}
	_dock(h, BoxContainer.ALIGNMENT_END)


# --- The branch card -----------------------------------------------------------------

func _build_card() -> void:
	card = PanelContainer.new()
	card.visible = false
	root.add_child(card)


func select(id: String) -> void:
	if id != "" and not sim.bud_open(id):
		id = ""
	selected = id
	world.show_ring(id)
	_rebuild_card()


func _rebuild_card() -> void:
	for c in card.get_children():
		card.remove_child(c)
		c.queue_free()
	_live_card.clear()
	card.visible = selected != ""
	if selected == "":
		return
	var id := selected
	var d: Dictionary = sim.bal.branches[id]
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 310
	card.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var name_l := label(d.name, 22, CREAM, true)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_l)
	top.add_child(ghost(button("Close", func() -> void: select(""))))
	var rate := label("", 16, SOFT)
	v.add_child(rate)
	var note := para("", 310, 15, TEAL)
	v.add_child(note)

	var row := HBoxContainer.new()
	v.add_child(row)
	var grow := button("", func() -> void: _grow(id))
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(grow)
	var amt := ghost(button("", func() -> void:
		amount = {1: 10, 10: -1, -1: 1}[amount]
		_refresh_card()))
	amt.tooltip_text = "How many Rings to grow at once"
	row.add_child(amt)
	var cost := label("", 15, SOFT)
	v.add_child(cost)

	var brush := button("Brush off the frost", func() -> void: sim.brush(id))
	v.add_child(brush)

	if id == "trunk":
		var oil := button("", func() -> void: sim.oil_gears())
		oil.tooltip_text = "Everything makes twice as much for a minute."
		v.add_child(oil)
		_live_card.append(func() -> void:
			oil.visible = sim.s.total.oil > 5.0
			var left := sim.oiled_left()
			oil.disabled = left > 0.0 or not sim.can_pay({"oil": sim.oiling_cost()})
			oil.text = "Oiled: %s left" % Sim.clock(left) if left > 0.0 else "Oil the gears · %s Oil" % Sim.fmt(sim.oiling_cost()))

	var line := ColorRect.new()
	line.color = Color(0.79, 0.63, 0.29, 0.35)
	line.custom_minimum_size.y = 1
	v.add_child(line)
	var fit_name := label("", 16, CREAM, true)
	v.add_child(fit_name)
	var fit_text := para("", 310, 15)
	v.add_child(fit_text)
	var fit := button("", func() -> void: sim.add_fitting(id))
	v.add_child(fit)

	_live_card.append(func() -> void:
		var r := int(sim.s.rings[id])
		rate.text = "Not grown yet" if r == 0 else "Ring %d · %s %s per tick" % [r, Sim.fmt(sim.out_rate[id]), txt.yield[d.makes]]
		var wait: String = sim.starved[id]
		note.add_theme_color_override("font_color", TEAL)
		if sim.frozen(id):
			note.text = "Frozen by the Stillness. Brush it to wake it."
		elif wait != "" and r > 0:
			note.text = "Slowest link: needs more %s" % txt.yield[wait]
			note.add_theme_color_override("font_color", WARN)
		else:
			var e := int(sim.bal.ring_bonus_every)
			note.text = txt.branch_notes[id] if r < 3 else "Ring %d makes this branch half as strong again." % ((r / e + 1) * e)
		brush.visible = float(sim.s.frost[id]) > 0.1
		var n := _want(id)
		grow.text = "Grow" if r == 0 else ("Grow" if n == 1 else "Graft on %d" % n)
		var c := sim.ring_cost(id, n)
		grow.disabled = not sim.can_pay(c)
		cost.text = "The first Ring is a gift from Pim" if sim.ring_is_free(id) and n == 1 else cost_text(c)
		amt.text = {1: "x1", 10: "x10", -1: "All"}[amount]
		var f := sim.next_fitting(id)
		fit.visible = not f.is_empty()
		if f.is_empty():
			fit_name.text = "Every Fitting is in place"
			fit_text.text = ""
		else:
			fit_name.text = "Fitting: " + f.name
			fit_text.text = f.text
			var fc := sim.fitting_cost(f)
			if r < int(f.ring):
				fit.text = "Needs Ring %d" % int(f.ring)
				fit.disabled = true
			else:
				fit.text = "Add · " + cost_text(fc)
				fit.disabled = not sim.can_pay(fc))
	_refresh_card()


func _want(id: String) -> int:
	return amount if amount > 0 else maxi(1, sim.max_rings(id))


func _grow(id: String) -> void:
	sim.grow(id, _want(id))


func _refresh_card() -> void:
	for f in _live_card:
		f.call()
	card.reset_size()


func cost_text(c: Dictionary) -> String:
	var out: Array[String] = []
	for y: String in c:
		out.append("%s %s" % [Sim.fmt(float(c[y])), txt.yield[y]])
	return ", ".join(out)


# --- Sliding panels ----------------------------------------------------------------------

func _build_panel() -> void:
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", plate(20))
	panel.visible = false
	root.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	panel_title = title("", 24)
	panel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(panel_title)
	top.add_child(ghost(button("Close", func() -> void: toggle_panel(""))))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	panel_body = VBoxContainer.new()
	panel_body.add_theme_constant_override("separation", 10)
	panel_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(panel_body)


func toggle_panel(id: String) -> void:
	if id == panel_open:
		id = ""
	if id != "" and panel_open == "":
		panel.position.x = root.size.x + 20.0
	panel_open = id
	if id != "":
		Game.sfx.play("wind", 0.5)
		_fill_panel()
	_place_panel()


func _place_panel() -> void:
	var w := 500.0
	panel.size = Vector2(w, root.size.y - 260.0)
	panel.position.y = 148.0


func _fill_panel() -> void:
	for c in panel_body.get_children():
		panel_body.remove_child(c)
		c.queue_free()
	_live.clear()
	match panel_open:
		"workbench": _panel_workbench()
		"movement": _panel_movement()
		"satchel": _panel_satchel()
		"archive": _panel_archive()
		"shears": _panel_prune()
		"settings": _panel_settings()
	for f in _live:
		f.call()


func _row(heading: String, text: String, b: Button = null) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color(0.17, 0.11, 0.055, 0.9), Color(0.45, 0.34, 0.16), 10, 1, 14))
	var h := HBoxContainer.new()
	p.add_child(h)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(label(heading, 18, CREAM, true))
	v.add_child(para(text, 200, 15))
	if b:
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
	panel_body.add_child(p)
	return p


func _panel_workbench() -> void:
	panel_title.text = "The Workbench"
	panel_body.add_child(para("Schematics for contraptions and comforts, paid for with Blossoms. They stay when you prune.", 420))
	for f: Dictionary in sim.bal.schematics:
		if not sim.schematic_known(f):
			continue
		var id: String = f.id
		if id in sim.s.schematics:
			_row(f.name, f.text).modulate = Color(0.8, 1.0, 0.92)
			continue
		var b := button(cost_text(sim.schematic_cost(f)), func() -> void: sim.draw_schematic(id))
		_row(f.name, f.text, b)
		_live.append(func() -> void: b.disabled = not sim.can_pay(sim.schematic_cost(f)))


func _panel_movement() -> void:
	panel_title.text = "The Movement"
	var l := label("", 17, TEAL, true)
	panel_body.add_child(l)
	panel_body.add_child(para("Set a Jewel in a wheel and it starts to turn. These skills are yours for good.", 420))
	var d := Dial.new()
	d.mode = "movement"
	d.skills = sim.bal.skills
	d.ranks = sim.s.skills
	d.custom_minimum_size = Vector2(440, 440)
	d.size = d.custom_minimum_size
	panel_body.add_child(d)
	var info := para("Point at a wheel to see its skill. Click to set a Jewel.", 420, 16, CREAM)
	info.custom_minimum_size.y = 74
	panel_body.add_child(info)
	for i in sim.bal.skills.size():
		var k: Dictionary = sim.bal.skills[i]
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.custom_minimum_size = Vector2(72, 72)
		b.position = d.slot_pos(i) - Vector2(36, 36)
		var say := func() -> void:
			var n := int(sim.s.skills.get(k.id, 0))
			info.text = "%s (%s), %d of %d\n%s" % [k.name, k.branch, n, int(k.ranks), k.text]
		b.mouse_entered.connect(say)
		b.pressed.connect(func() -> void:
			sim.set_jewel(k.id)
			say.call())
		d.add_child(b)
	_live.append(func() -> void: l.text = "Keeper Level %d, %s · %d Jewel%s to set" % [sim.s.level, sim.rank(), sim.s.jewels, "" if sim.s.jewels == 1 else "s"])


func _panel_satchel() -> void:
	panel_title.text = "Pim's Satchel"
	var any := false
	for tier: String in sim.bal.boxes:
		var n := int(sim.s.boxes.get(tier, 0))
		if n > 0:
			any = true
			_row("%s x%d" % [sim.bal.boxes[tier].name, n], "Wind the key, hear its tune, see what's inside.", button("Wind", func() -> void: open_box(tier)))
	for id: String in sim.bal.items:
		var n := int(sim.s.items.get(id, 0))
		if n > 0:
			any = true
			var d: Dictionary = sim.bal.items[id]
			_row("%s x%d" % [d.name, n], d.text, button("Use", func() -> void: sim.use_item(id)))
	if not any:
		panel_body.add_child(para("Empty for now. Chimes, Favors and golden Fruit bring Music Boxes.", 420))
	panel_body.add_child(label("Pim's Lessons, %d of %d learned" % [sim.s.learned.size(), sim.bal.lesson_rewards.size()], 18, TEAL, true))
	for l: Dictionary in sim.bal.lesson_rewards:
		var done: bool = l.id in sim.s.learned
		var p := _row(l.name, ("Learned: " if done else "Brings: ") + l.text)
		p.modulate = Color(0.8, 1.0, 0.92) if done else Color.WHITE
	panel_body.add_child(para("Hear a lesson again:", 420, 16, CREAM))
	var flow := HFlowContainer.new()
	for l: Dictionary in txt.lessons:
		if l.has("title") and l.id != "star" and l.id in sim.s.lessons:
			flow.add_child(ghost(button(l.title, func() -> void: hear_again(l))))
	panel_body.add_child(flow)


func hear_again(l: Dictionary) -> void:
	if not lesson.visible:
		start_talk(l, Callable(), true)


func _panel_archive() -> void:
	panel_title.text = "Wren's Archive"
	var known := false
	for f: Dictionary in sim.bal.favors:
		if sim.favor_open(f):
			if not known:
				panel_body.add_child(label("Favors", 18, TEAL, true))
			known = true
			var done: bool = f.id in sim.s.favors
			var p := _row("%s: %s" % [txt.people[f.who], f.name], f.text)
			var l := label("Done" if done else "", 15, TEAL)
			p.get_child(0).get_child(0).add_child(l)
			if not done:
				_live.append(func() -> void: l.text = "%s so far this season" % Sim.fmt(sim.stat_of(f.stat)))
	if not sim.s.roots.is_empty():
		panel_body.add_child(label("Roots", 18, TEAL, true))
	for who: String in sim.s.roots:
		var h := HBoxContainer.new()
		h.add_child(_portrait(who, 84, "happy" if sim.roots_tier(who) > 1 else "neutral"))
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(label(txt.people[who], 18, CREAM, true))
		v.add_child(para(roots_text(who), 320, 15))
		h.add_child(v)
		panel_body.add_child(h)
	panel_body.add_child(label("Journal pages, %d of %d" % [sim.s.pages.size(), txt.pages.size()], 18, TEAL, true))
	if not sim.s.pages.is_empty():
		var h := HBoxContainer.new()
		h.add_child(_portrait("ottilie", 120))
		h.add_child(para("Ottilie Vane, clockmaker of Hollowmere. Nobody has seen her since the tree was wound.", 290))
		panel_body.add_child(h)
	for id: String in txt.pages:
		if id in sim.s.pages:
			panel_body.add_child(_page(id, 420))
		else:
			_row("A missing page", "Keep tending. Pages turn up in odd places.").modulate.a = 0.55
	if not sim.s.trinkets.is_empty():
		panel_body.add_child(label("Trinkets", 18, TEAL, true))
		for d: Dictionary in sim.bal.trinkets:
			if d.id in sim.s.trinkets:
				_row(d.name, d.text)
	if not sim.s.traits.is_empty():
		panel_body.add_child(label("Graft traits this tree remembers", 18, TEAL, true))
		for id: String in sim.s.traits:
			var t := sim.trait_by(id)
			_row("%s (%s)" % [t.name, t.style], t.text)


func roots_text(who: String) -> String:
	var tiers: Array = sim.bal.roots.tiers
	var at := sim.roots_tier(who)
	var now: String = tiers[at - 1].name if at > 0 else "Newly met"
	if at >= tiers.size():
		return now + ". These Roots have settled in well."
	return "%s. Roots %d of %d toward %s." % [now, int(sim.s.roots[who]), int(tiers[at].at), tiers[at].name]


func _page(id: String, w: float) -> PanelContainer:
	var pg: Dictionary = txt.pages[id]
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color(0.95, 0.90, 0.77), Color(0.62, 0.48, 0.25), 4, 1, 22))
	var v := VBoxContainer.new()
	p.add_child(v)
	v.add_child(label(pg.title, 18, Color(0.35, 0.20, 0.08), true))
	v.add_child(para(tx(pg.body), w - 50, 17, Color(0.24, 0.16, 0.09)))
	return p


func _panel_prune() -> void:
	panel_title.text = "Pruning"
	if not sim.s.offer.is_empty():
		panel_body.add_child(para("Choose Graft traits for this tree. They last through every Pruning. Grafts you don't spend are kept.", 420))
		var g := label("", 18, TEAL, true)
		panel_body.add_child(g)
		_live.append(func() -> void: g.text = "%d Graft%s to spend" % [sim.s.grafts, "" if sim.s.grafts == 1 else "s"])
		for id: String in sim.s.offer:
			var t := sim.trait_by(id)
			var b := button("%d Grafts" % int(t.cost), func() -> void: sim.take_trait(id))
			_row("%s (%s)" % [t.name, t.style], t.text, b)
			_live.append(func() -> void: b.disabled = int(sim.s.grafts) < int(t.cost))
	if sim.s.fresh_cut:
		panel_body.add_child(para("This is the time to change the Tempo. Until you grow the next Ring, the Ledger lets you raise it.", 420))
		panel_body.add_child(ghost(button("Open the Ledger", func() -> void: toggle_panel.call_deferred("settings"))))
	var head := label("Cut the tree back", 18, TEAL, true)
	panel_body.add_child(head)
	panel_body.add_child(para("You lose your Yield, Rings and Fittings. You keep Grafts, Graft traits, Schematics, the Movement, the Satchel and the Thaw.", 420))
	var l := para("", 420, 17, CREAM)
	panel_body.add_child(l)
	var go := button("Prune the tree", func() -> void: _confirm_prune())
	panel_body.add_child(go)
	_live.append(func() -> void:
		var n := sim.grafts_pending()
		go.disabled = not sim.can_prune()
		var next := "Next Graft at %s Fruit. This tree has made %s." % [Sim.fmt(sim.fruit_for_grafts(n + 1)), Sim.fmt(sim.s.made.fruit)]
		l.text = "Pruning now brings %d Grafts. %s" % [n, next] if sim.can_prune() else "Needs %d Grafts' worth of Fruit: %s of %s." % [sim.prune_min(), Sim.fmt(sim.s.made.fruit), Sim.fmt(sim.fruit_for_grafts(sim.prune_min()))])


func _confirm_prune() -> void:
	var v := _open_modal("Prune the tree?", 460)
	v.add_child(para("The tree goes back to a stump and you gain %d Grafts. Your Yield, Rings and Fittings are lost." % sim.grafts_pending(), 460, 17))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_child(ghost(button("Not yet", close_modal)))
	h.add_child(button("Prune the tree", func() -> void:
		close_modal()
		sim.prune()))
	v.add_child(h)


func _panel_settings() -> void:
	panel_title.text = "The Apprentice's Ledger"
	var led: Dictionary = sim.s.ledger
	_row(Ledger.called(led), "I identify as: %s%s" % [led.identity, ", " + led.pronoun if led.identity == "Other" else ""], button("Change", func() -> void: _ledger_name()))
	panel_body.add_child(label("Tempo", 18, TEAL, true))
	for d: Dictionary in sim.bal.tempos:
		var id: String = d.id
		var now: bool = id == sim.s.tempo
		var lower := sim.tempo_index(id) < sim.tempo_index(sim.s.tempo)
		var b: Button = null
		if not now:
			b = button("Lower" if lower else ("Raise" if sim.can_set_tempo(id) else "At a Prune"), func() -> void: _confirm_tempo(d))
			b.disabled = not sim.can_set_tempo(id)
		var p := _row("%s (%s)" % [d.name, d.plain], txt.tempos[id], b)
		if now:
			p.modulate = Color(0.8, 1.0, 0.92)
			p.tooltip_text = tempo_levers(d)
	panel_body.add_child(para("You can lower the Tempo at any time. It can be raised just after a Prune, before the first new Ring.", 420, 15))
	panel_body.add_child(label("Settings", 18, TEAL, true))
	var st := Game.settings
	var choice := func(name: String, key: String, opts: Array) -> void:
		var h := HBoxContainer.new()
		var l := label(name, 17)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		for o: Array in opts:
			var b := button(o[0], func() -> void:
				st[key] = o[1]
				Game.apply_settings()
				world.set_quality(int(st.quality))
				_fill_panel())
			if st[key] != o[1]:
				ghost(b)
			h.add_child(b)
		panel_body.add_child(h)
	choice.call("Picture detail", "quality", [["Low", 0], ["Medium", 1], ["High", 2]])
	choice.call("Frames per second", "fps", [["30", 30], ["60", 60], ["120", 120]])
	choice.call("Full screen", "fullscreen", [["Off", false], ["On", true]])
	choice.call("Volume", "volume", [["Off", 0.0], ["Soft", 0.35], ["Full", 0.7]])
	choice.call("Music box", "music", [["Off", false], ["On", true]])
	panel_body.add_child(para("The orchard is kept every 20 seconds and whenever you leave. With the window in the background it draws only a few frames per second, and the tree keeps ticking.", 420, 15))
	panel_body.add_child(button("Close the game", Game.quit))
	panel_body.add_child(ghost(button("Start a new orchard", _confirm_over)))
	panel_body.add_child(para("Act I prototype %s. Character portraits were made with AI tools." % ProjectSettings.get_setting("application/config/version"), 420, 14))


func _confirm_over() -> void:
	var v := _open_modal("Start a new orchard?", 460)
	v.add_child(para("You begin again from the first tick. Your present orchard is set aside as a backup file, but the game can't bring it back by itself.", 460, 17))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_child(ghost(button("Keep this one", close_modal)))
	h.add_child(button("Start anew", Game.start_over))
	v.add_child(h)


# --- Arriving, and the Apprentice's Ledger -------------------------------------------------

## The note, Pim, the Ledger and Pim's question, picking up wherever it was left.
func _arrive() -> void:
	if not _arriving:
		return
	_draft = {"name": "", "identity": "", "pronoun": "they", "tempo": "true_seasons"}
	if sim.s.ledger.signed:
		_ask_lessons()
	elif not sim.begun():
		show_page("note", func() -> void: start_talk(txt.arrival.greet, _open_ledger))
	else:
		while veil.visible:
			await get_tree().create_timer(0.3).timeout
		start_talk(txt.arrival.again, _open_ledger)


func _open_ledger() -> void:
	world.at_desk = true
	await get_tree().create_timer(1.1).timeout
	_ledger_name()


func _ask_lessons() -> void:
	start_talk(txt.arrival.ask, func() -> void:
		_arriving = false
		if sim.s.lessons_mode == "skip":
			_show_presents())


func _show_presents() -> void:
	var v := _open_modal("Every lesson, wrapped up", 460)
	for l: Dictionary in sim.bal.lesson_rewards:
		v.add_child(para(l.text, 460, 18, CREAM))
	for d: Dictionary in sim.bal.trinkets:
		v.add_child(label(d.name, 20, TEAL, true))
		v.add_child(para(d.text, 460, 15))
	v.add_child(button("Thank you, Pim", close_modal))


func _parchment(v: VBoxContainer) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color(0.95, 0.90, 0.77), Color(0.62, 0.48, 0.25), 4, 1, 24))
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	p.add_child(inner)
	v.add_child(p)
	return inner


## A row of choices on parchment. The picked one is inked in.
func _choices(opts: Array, key: String, after: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	var all: Array[Button] = []
	var paint := func() -> void:
		for i in opts.size():
			_ink(all[i], _draft[key] == opts[i][1])
	for o: Array in opts:
		var b := button(o[0], func() -> void:
			_draft[key] = o[1]
			Game.sfx.note(12, 0.12)
			paint.call()
			after.call())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		all.append(b)
		h.add_child(b)
	paint.call()
	return h


func _ink(b: Button, on: bool) -> void:
	for st: String in ["normal", "hover", "pressed"]:
		var bg := Color(0.42, 0.24, 0.10) if on else (Color(0.88, 0.79, 0.58) if st == "hover" else Color(0.97, 0.93, 0.82))
		b.add_theme_stylebox_override(st, box(bg, Color(0.55, 0.38, 0.18), 8, 1, 12))
	for c: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, CREAM if on else INK)


## Page 1: a name and how you identify. Also used later to change either.
func _ledger_name() -> void:
	var first: bool = not sim.s.ledger.signed
	if not first:
		_draft = sim.s.ledger.duplicate()
	var v := _open_modal("The Apprentice's Ledger", 600)
	var page := _parchment(v)
	var dark := Color(0.24, 0.16, 0.09)
	page.add_child(label(txt.ledger.name, 19, dark, true))
	var h := HBoxContainer.new()
	page.add_child(h)
	var field := LineEdit.new()
	field.name = "NameField"
	field.text = _draft.name
	field.placeholder_text = "Your name"
	field.max_length = Ledger.LONGEST
	field.context_menu_enabled = false
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_theme_font_size_override("font_size", 22)
	field.add_theme_color_override("font_color", dark)
	field.add_theme_color_override("caret_color", dark)
	field.add_theme_color_override("font_placeholder_color", Color(0.24, 0.16, 0.09, 0.45))
	for st: String in ["normal", "focus"]:
		field.add_theme_stylebox_override(st, box(Color(1.0, 0.97, 0.89), Color(0.55, 0.38, 0.18), 6, 2 if st == "focus" else 1, 12))
	h.add_child(field)
	h.add_child(button("Pick one for me", func() -> void:
		field.text = Ledger.pick(field.text)
		field.text_changed.emit(field.text)))
	var trouble := para("", 540, 16, Color(0.62, 0.20, 0.10))
	trouble.custom_minimum_size.y = 22
	page.add_child(trouble)
	page.add_child(label("I identify as", 19, dark, true))
	var other := VBoxContainer.new()
	var go := button("Turn the page" if first else "Keep it", func() -> void: _ledger_keep(first))
	var look := func() -> void:
		_draft.name = field.text
		var wrong := Ledger.problem(field.text)
		# Say nothing until there is something to mend.
		trouble.text = wrong if Ledger.tidy(field.text).length() >= Ledger.SHORTEST else ""
		other.visible = _draft.identity == "Other"
		go.disabled = wrong != "" or _draft.identity == ""
	page.add_child(_choices(Ledger.IDENTITIES.map(func(i: String) -> Array: return [i, i]), "identity", look))
	other.add_child(para("When people talk about you, they should say", 540, 17, dark))
	other.add_child(_choices([["he / him", "he"], ["she / her", "she"], ["they / them", "they"]], "pronoun", look))
	page.add_child(other)
	page.add_child(para("You can change this whenever you like.", 540, 15, Color(0.45, 0.33, 0.2)))
	field.text_changed.connect(func(_s: String) -> void: look.call())
	field.text_submitted.connect(func(_s: String) -> void:
		if not go.disabled:
			_ledger_keep(first))
	look.call()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	if not first:
		row.add_child(ghost(button("Leave it as it was", close_modal)))
	row.add_child(go)
	v.add_child(row)


func _ledger_keep(first: bool) -> void:
	Game.sfx.play("brush", 0.4, 1.3)
	if first:
		_ledger_tempo.call_deferred()
	elif sim.sign_ledger(_draft.name, _draft.identity, _draft.pronoun):
		close_modal()


## Page 2: the Tempo.
func _ledger_tempo() -> void:
	var v := _open_modal("The Apprentice's Ledger", 600)
	var page := _parchment(v)
	var dark := Color(0.24, 0.16, 0.09)
	page.add_child(label(txt.ledger.tempo, 19, dark, true))
	var rows: Array[Button] = []
	var levers := para("", 540, 15, Color(0.45, 0.33, 0.2))
	levers.custom_minimum_size.y = 44
	var paint := func() -> void:
		for i in rows.size():
			var on: bool = sim.bal.tempos[i].id == _draft.tempo
			_ink(rows[i], on)
			for l: Label in rows[i].find_children("*", "Label", true, false):
				l.add_theme_color_override("font_color", CREAM if on else dark)
			if on:
				levers.text = tempo_levers(sim.bal.tempos[i])
	for d: Dictionary in sim.bal.tempos:
		var b := button("", func() -> void:
			_draft.tempo = d.id
			Game.sfx.note(12, 0.12)
			paint.call())
		b.name = d.id
		b.custom_minimum_size = Vector2(540, 64)
		var t := VBoxContainer.new()
		t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		t.add_theme_constant_override("separation", 0)
		t.add_child(label("%s  (%s)" % [d.name, d.plain], 18, dark, true))
		t.add_child(label(txt.tempos[d.id], 15, dark))
		b.add_child(t)
		rows.append(b)
		page.add_child(b)
	page.add_child(levers)
	paint.call()
	page.add_child(para("The story and its endings are the same on every Tempo. You can lower it any time, and raise it when you prune.", 540, 15, Color(0.45, 0.33, 0.2)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(ghost(button("Turn back", func() -> void: _ledger_name.call_deferred())))
	row.add_child(button("Sign the Ledger", _ledger_sign))
	v.add_child(row)


func tempo_levers(d: Dictionary) -> String:
	return "Yield x%s · Costs x%s · Frost x%s · Craft x%s · Roots x%s · Keeps %d%% of the tick rate while you're away" % [d.out, d.cost, d.frost, d.craft, d.roots, roundi(float(d.offline) * 100.0)]


func _ledger_sign() -> void:
	if not sim.sign_ledger(_draft.name, _draft.identity, _draft.pronoun, _draft.tempo):
		return
	Game.sfx.tune([7, 12, 16, 19], 0.1, 0.35)
	close_modal()
	world.at_desk = false
	Game.save()
	if sim.begun():
		_arriving = false
	else:
		_ask_lessons()


func _confirm_tempo(d: Dictionary) -> void:
	var v := _open_modal("Change the Tempo?", 460)
	v.add_child(para("%s (%s). %s" % [d.name, d.plain, txt.tempos[d.id]], 460, 17, CREAM))
	v.add_child(para(tempo_levers(d), 460, 15))
	if sim.tempo_index(d.id) < sim.tempo_index(sim.s.tempo):
		v.add_child(para("To raise it again you'll need to prune the tree first." if not sim.s.fresh_cut else "You can still raise it until you grow the next Ring.", 460, 15))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_child(ghost(button("Leave it", close_modal)))
	h.add_child(button("Change it", func() -> void:
		close_modal()
		sim.set_tempo(d.id)))
	v.add_child(h)


# --- Pim's Lessons -------------------------------------------------------------------------

## Fills in the words people use for the player.
func tx(s: String) -> String:
	return Ledger.fill(s, sim.s.ledger)


## A character's portrait in one mood. Falls back to neutral if that mood isn't drawn.
func face(who: String, mood := "neutral") -> Texture2D:
	var key := who + "/" + mood
	if not _faces.has(key):
		var path := "res://art/portraits/%s.png" % key
		_faces[key] = load(path) if ResourceLoader.exists(path) else face(who)
	return _faces[key]


func _face_rect(tex: Texture2D, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.custom_minimum_size = Vector2(px, px * 1.15)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _portrait(who: String, px: float, mood := "neutral") -> PanelContainer:
	var f := PanelContainer.new()
	var sb := box(Color(0.23, 0.16, 0.09), Color(0.90, 0.71, 0.34), 12, 3, 3)
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	f.add_theme_stylebox_override("panel", sb)
	f.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(_face_rect(face(who, mood), px))
	return f


func _build_lesson() -> void:
	lesson = PanelContainer.new()
	lesson.visible = false
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	lesson.add_child(h)
	var pic := _portrait("pim", 138)
	lesson_old = pic.get_child(0)
	lesson_old.modulate.a = 0.0
	lesson_pic = _face_rect(lesson_old.texture, 138)
	pic.add_child(lesson_pic)
	h.add_child(pic)
	var v := VBoxContainer.new()
	h.add_child(v)
	lesson_name = title("Pim", 20)
	v.add_child(lesson_name)
	lesson_text = para("", 340, 18, CREAM)
	lesson_text.custom_minimum_size.y = 92
	lesson_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(lesson_text)
	lesson_more = button("Next", _next_line)
	lesson_more.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(lesson_more)
	reply_box = VBoxContainer.new()
	reply_box.visible = false
	v.add_child(reply_box)
	_pin(lesson, Control.PRESET_BOTTOM_LEFT, Vector2(20, -100))


func _check_lessons() -> void:
	if _arriving:
		return
	for l: Dictionary in txt.lessons:
		if l.id in sim.s.lessons or _seen.has(l.id):
			continue
		if sim.stat_of(l.stat) >= float(l.target):
			_seen[l.id] = true
			if sim.fits(l):
				_queue.append(l)
			else:
				sim.s.lessons.append(l.id)
	if not lesson.visible and not veil.visible and not _queue.is_empty():
		start_talk(_queue.pop_front())


func start_talk(l: Dictionary, then := Callable(), replay := false) -> void:
	_talk = l
	_then = then
	_replay = replay
	_lines = l.lines.duplicate() if replay else l.lines.filter(sim.fits)
	_replies = [] if replay else l.get("replies", []).filter(sim.fits)
	reply_box.visible = false
	lesson_text.text = ""
	lesson.visible = true
	lesson.modulate.a = 0.0
	create_tween().tween_property(lesson, "modulate:a", 1.0, 0.35)
	lesson_pic.texture = null
	_next_line()


func _next_line() -> void:
	if lesson_text.visible_ratio < 1.0 and lesson_text.text != "":
		lesson_text.visible_ratio = 1.0
		_offer_replies()
		return
	if _lines.is_empty():
		if _replies.is_empty():
			_end_talk()
		return
	var line: Dictionary = _lines.pop_front()
	var who: String = line.get("who", _talk.who)
	var mood: String = line.get("mood", "neutral")
	lesson_name.text = txt.people[who]
	_set_face(face(who, mood))
	lesson_text.text = tx(line.text)
	lesson_text.visible_ratio = 0.0
	_type = 0.0
	lesson_more.visible = true
	lesson_more.text = "Right" if _lines.is_empty() and _replies.is_empty() else "Next"
	if who == "pim":
		if mood in ["happy", "determined"]:
			world.pim.cheer()
		Game.sfx.note(19, 0.16)
		Game.sfx.note(24 if mood != "sad" else 16, 0.12)


## Swaps the mood with a quick crossfade.
func _set_face(tex: Texture2D) -> void:
	if lesson_pic.texture == tex:
		return
	if _fade:
		_fade.kill()
	lesson_old.texture = lesson_pic.texture
	lesson_pic.texture = tex
	if lesson_old.texture == null:
		lesson_old.modulate.a = 0.0
		lesson_pic.modulate.a = 1.0
		return
	lesson_old.modulate.a = 1.0
	lesson_pic.modulate.a = 0.0
	_fade = create_tween().set_parallel()
	_fade.tween_property(lesson_pic, "modulate:a", 1.0, 0.15)
	_fade.tween_property(lesson_old, "modulate:a", 0.0, 0.15)


## Once the last line is read, the Next button gives way to the replies.
func _offer_replies() -> void:
	if not _lines.is_empty() or _replies.is_empty() or reply_box.visible:
		return
	for c in reply_box.get_children():
		reply_box.remove_child(c)
		c.queue_free()
	for r: Dictionary in _replies:
		var b := ghost(button(tx(r.text), func() -> void: _reply(r)))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		reply_box.add_child(b)
	lesson_more.visible = false
	reply_box.visible = true


func _reply(r: Dictionary) -> void:
	if _replies.is_empty():
		return
	_replies = []
	reply_box.visible = false
	Game.sfx.note(12, 0.2)
	# Kept at once, so leaving mid-conversation never loses or repeats an answer.
	sim.s.lessons.append(_talk.id)
	sim.answer(_talk.id, r)
	if r.has("lessons"):
		sim.begin_lessons(r.lessons)
	_lines = r.get("answer", []).filter(sim.fits) + _talk.get("after", []).filter(sim.fits)
	if _lines.is_empty():
		_end_talk()
	else:
		_next_line()


func _end_talk() -> void:
	if not _replay and not _talk.id in sim.s.lessons:
		sim.s.lessons.append(_talk.id)
	lesson.visible = false
	lesson_text.text = ""
	if _then.is_valid():
		_then.call()

func _build_bark() -> void:
	bark = PanelContainer.new()
	bark.add_theme_stylebox_override("panel", box(Color(0.97, 0.93, 0.84), Color(0.71, 0.54, 0.23), 16, 2, 16))
	bark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bark_l = para("", 230, 16, Color(0.23, 0.15, 0.06))
	bark.add_child(bark_l)
	bark.visible = false
	root.add_child(bark)


func say(s: String, sec := 6.0) -> void:
	bark_l.text = s
	bark.visible = true
	bark.reset_size()
	bark_t = sec
	world.pim.cheer()


# --- Notices and modals ------------------------------------------------------------------------

func _build_toasts() -> void:
	toasts = VBoxContainer.new()
	toasts.alignment = BoxContainer.ALIGNMENT_BEGIN
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pin(toasts, Control.PRESET_CENTER_TOP, Vector2(0, 22))


func toast(s: String, col := CREAM) -> void:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add_child(label(s, 17, col, true))
	toasts.add_child(p)
	if toasts.get_child_count() > 4:
		toasts.get_child(0).queue_free()
	var tw := p.create_tween()
	p.modulate.a = 0.0
	tw.tween_property(p, "modulate:a", 1.0, 0.25)
	tw.tween_interval(3.6)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func float_text(at: Vector3, s: String, col := Color(1.0, 0.88, 0.55)) -> void:
	if world.cam.is_position_behind(at):
		return
	var l := label(s, 22, col, true)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0, 0.9))
	l.add_theme_constant_override("outline_size", 6)
	root.add_child(l)
	root.move_child(l, 0)
	l.position = world.cam.unproject_position(at) + Vector2(randf_range(-24, 24), -20)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 70.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)


func _build_modal() -> void:
	veil = ColorRect.new()
	veil.color = Color(0.04, 0.02, 0.01, 0.6)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.visible = false
	root.add_child(veil)
	modal_mid = CenterContainer.new()
	modal_mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.add_child(modal_mid)
	modal = PanelContainer.new()
	modal.add_theme_stylebox_override("panel", plate(28, 18))
	modal_mid.add_child(modal)


func _open_modal(head: String, w: float) -> VBoxContainer:
	for c in modal.get_children():
		modal.remove_child(c)
		c.queue_free()
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = w
	v.add_theme_constant_override("separation", 14)
	modal.add_child(v)
	v.add_child(title(head, 26))
	# At the workbench the page sits to one side, so the Ledger itself shows.
	modal_mid.offset_left = 440.0 if world.at_desk else 0.0
	veil.color.a = 0.3 if world.at_desk else 0.6
	veil.visible = true
	return v


func close_modal() -> void:
	veil.visible = false


func open_box(tier: String) -> void:
	var found := sim.wind_box(tier)
	if found.is_empty():
		return
	var v := _open_modal(sim.bal.boxes[tier].name, 420)
	var line := para("Click, click, click...", 420, 18)
	v.add_child(line)
	Game.sfx.tune([0, 7, 12, 16, 19] if tier == "tin" else [0, 4, 7, 12, 11, 12, 16, 19, 24], 0.15, 0.4)
	Game.sfx.play("wind", 0.7)
	await get_tree().create_timer(0.9).timeout
	if not veil.visible or not is_instance_valid(line):
		return
	line.text = "The lid springs open. Inside:"
	for f: Dictionary in found:
		if f.has("gears"):
			v.add_child(label("%s Gears" % Sim.fmt(f.gears), 20, Color(1.0, 0.86, 0.5), true))
		else:
			var d: Dictionary = sim.bal.items[f.item]
			v.add_child(label(d.name, 20, TEAL, true))
			v.add_child(para(d.text + " It's in the Satchel.", 420, 15))
	v.add_child(button("Lovely", close_modal))
	if panel_open == "satchel":
		_fill_panel()


func show_report(r: Dictionary) -> void:
	var v := _open_modal("Pim's Report", 480)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	v.add_child(h)
	h.add_child(_portrait("pim", 130, "worried" if r.frost else "happy"))
	var t := VBoxContainer.new()
	h.add_child(t)
	var gone := float(r.gone)
	var line := "You were away for %s. The tree kept ticking." % Sim.clock(gone)
	if gone > sim.hold_seconds() + 60.0:
		line = "You were away for %s. Your mainspring holds %s, so the tree ran that long." % [Sim.clock(gone), Sim.clock(sim.hold_seconds())]
	t.add_child(para(line, 320, 17, CREAM))
	for y: String in Sim.YIELDS:
		if r.made[y] >= 1.0:
			var row := HBoxContainer.new()
			row.add_child(Icon.make(y, 24))
			row.add_child(label("%s %s" % [Sim.fmt(r.made[y]), txt.yield[y]], 18, CREAM, true))
			t.add_child(row)
	if int(r.seasons) > 0:
		t.add_child(para("%d season%s went by." % [r.seasons, "" if r.seasons == 1 else "s"], 320, 15))
	if r.frost:
		t.add_child(para("There's a little frost on the branches. I did what I could.", 320, 15))
	t.add_child(para("Tempo: %s. Away from home it keeps %d%% of its tick rate." % [sim.tp.name, roundi(float(sim.tp.offline) * 100.0)], 320, 15))
	v.add_child(button("Back to it", close_modal))


func show_page(id: String, then := Callable()) -> void:
	var v := _open_modal("A journal page", 480)
	var h := HBoxContainer.new()
	h.add_child(_portrait("ottilie", 130, txt.pages[id].mood))
	h.add_child(_page(id, 400))
	v.add_child(h)
	v.add_child(button("Keep it in the Archive", func() -> void:
		sim.s.read[id] = 1
		close_modal()
		if then.is_valid():
			then.call()))


# --- Events -----------------------------------------------------------------------------------------

func _on_event(kind: String, d: Dictionary) -> void:
	if sim.away:
		return
	match kind:
		"chime":
			watch.flash = 1.0
			toast("Chime! " + d.text)
			Game.sfx.tune([12, 16, 19, 24], 0.11, 0.4)
		"level":
			toast("Keeper Level %d. A Jewel for the Movement." % d.level, TEAL)
		"box":
			toast("%s, in Pim's Satchel" % sim.bal.boxes[d.tier].name, SOFT)
		"page":
			_queue_page(d.id)
		"season":
			say(txt.seasons[d.season].bark)
		"frozen":
			say("The %s has stopped! Quick, brush it." % sim.bal.branches[d.branch].name)
		"grow", "fitting", "brushed", "oiled":
			_refresh_card()
		"schematic", "jewel", "trait", "used", "favor":
			if panel_open != "":
				# Let the button that was clicked finish before it is replaced.
				_fill_panel.call_deferred()
			if d.has("name"):
				toast({"schematic": "Schematic drawn up: ", "jewel": "Jewel set: ", "trait": "Graft trait taken: ", "used": "Used: ", "favor": "Favor done: "}[kind] + d.name, TEAL)
		"learned":
			toast("Lesson learned: " + d.text, TEAL)
			if panel_open == "satchel":
				_fill_panel.call_deferred()
		"trinket":
			toast("%s: %s" % [d.name, d.text], TEAL)
		"tempo", "ledger":
			if kind == "tempo":
				toast("The Tempo is now " + d.name, TEAL)
			if panel_open != "":
				_fill_panel.call_deferred()
		"roots":
			if d.new_tier:
				toast("%s's Roots: %s" % [txt.people[d.who], sim.bal.roots.tiers[d.tier - 1].name], TEAL)
				toast(tx(txt.roots[d.who][d.tier - 1]), SOFT)
			else:
				toast("%s's Roots grow a little deeper" % txt.people[d.who], SOFT)
			if panel_open != "":
				_fill_panel.call_deferred()
		"pruned":
			select("")
			toast("Pruned. You gained %d Grafts." % d.grafts, TEAL)
			panel_open = ""
			toggle_panel.call_deferred("shears")
		"thaw":
			toast("The Thaw spreads: Ring %d" % d.ring, TEAL)


func _queue_page(id: String) -> void:
	while veil.visible or lesson.visible or _arriving:
		await get_tree().create_timer(0.5).timeout
	show_page(id)


# --- Every frame --------------------------------------------------------------------------------------

func advance(dt: float) -> void:
	watch.a = sim.chime_progress()
	watch.b = sim.s.craft / sim.craft_needed()
	year.season = int(sim.s.season)
	year.a = sim.s.season_t / sim.season_len()
	for y: String in res:
		res[y].n.text = Sim.fmt(floorf(sim.s["yield"][y]))
	if lesson.visible and lesson_text.visible_ratio < 1.0:
		_type += dt
		lesson_text.visible_ratio = minf(1.0, _type * 48.0 / maxf(1.0, lesson_text.text.length()))
		if lesson_text.visible_ratio >= 1.0:
			_offer_replies()
	if lesson.visible:
		lesson.size = lesson.get_combined_minimum_size()
		lesson.position = Vector2(20.0, root.size.y - 100.0 - lesson.size.y)
	_slow += dt
	if _slow >= 0.2:
		_slow = 0.0
		refresh()
	if card.visible:
		var at := world.tree.gear_pos(selected)
		var p := world.cam.unproject_position(at)
		var px := _pixel_radius(at, world.tree.gear_radius(selected))
		var x := p.x + px + 26.0
		if (p.x < root.size.x * 0.49 and selected != "trunk") or x + card.size.x > root.size.x - 16.0 or (panel_open != "" and x + card.size.x > panel.position.x):
			x = p.x - px - 26.0 - card.size.x
		x = clampf(x, 16.0, root.size.x - card.size.x - 16.0)
		# Sit above the conversation box when the two would overlap.
		var floor_y := lesson.position.y - 10.0 if lesson.visible and x < lesson.position.x + lesson.size.x else root.size.y - 110.0
		card.position = Vector2(x, clampf(p.y - card.size.y * 0.5, 130.0, maxf(130.0, floor_y - card.size.y)))
		world.show_ring(selected)
	bark_t -= dt
	if bark.visible:
		var p := world.cam.unproject_position(world.pim.global_position + Vector3(0, 0.75, 0))
		bark.position = Vector2(p.x - bark.size.x * 0.8, p.y - bark.size.y - 12.0)
		bark.modulate.a = clampf(bark_t * 2.0, 0.0, 1.0)
		bark.visible = bark_t > 0.0 and not lesson.visible
	var goal := root.size.x - panel.size.x - 20.0 if panel_open != "" else root.size.x + 30.0
	panel.position.x = lerpf(panel.position.x, goal, 1.0 - exp(-dt * 12.0))
	panel.visible = panel_open != "" or panel.position.x < root.size.x
	if panel.visible:
		_place_panel()


func _pixel_radius(at: Vector3, r: float) -> float:
	var side := world.cam.global_basis.x * r
	return world.cam.unproject_position(at + side).distance_to(world.cam.unproject_position(at))


func refresh() -> void:
	chime_l.text = sim.chime().text
	level_l.text = "Keeper Level %d · %s" % [sim.s.level, sim.rank()]
	var se := sim.season()
	season_l.text = txt.seasons[se].name
	season_note.text = "%s %s left" % [txt.seasons[se].note, Sim.clock(sim.season_len() - sim.s.season_t)]
	season_key.visible = int(sim.s.items.get("season_key", 0)) > 0
	for y: String in res:
		res[y].cell.visible = y == "gears" or sim.s.total[y] > 0.0
		var n: float = sim.net[y]
		res[y].r.text = "%s %s%s" % [txt.yield[y], "+" if n >= 0.0 else "-", Sim.fmt(absf(n))] if absf(n) >= 0.05 else txt.yield[y]
	for c in boosts_box.get_children():
		boosts_box.remove_child(c)
		c.queue_free()
	for b: Dictionary in sim.s.boosts:
		boosts_box.add_child(_shade(label("%s  x%d  %s" % [b.name, int(b.mul), Sim.clock(b.left)], 15, TEAL, true)))
	if int(sim.s.ward) > 0:
		boosts_box.add_child(_shade(label("Frost Ward, until spring", 15, TEAL, true)))
	_medal("shears", sim.can_prune() or int(sim.s.prunes) > 0 or not sim.s.offer.is_empty(), 1 if sim.can_prune() else 0, true)
	var ready_n := 0
	for f: Dictionary in sim.bal.schematics:
		if not f.id in sim.s.schematics and sim.schematic_known(f) and sim.can_pay(sim.schematic_cost(f)):
			ready_n += 1
	_medal("workbench", sim.s.total.blossoms > 0.0, ready_n)
	_medal("movement", int(sim.s.level) > 1, int(sim.s.jewels))
	var boxes := 0
	for t: String in sim.s.boxes:
		boxes += int(sim.s.boxes[t])
	_medal("satchel", int(sim.s.boxes_got) > 0 or not sim.s.items.is_empty() or sim.begun(), boxes)
	_medal("archive", sim.begun(), 0)
	_medal("settings", not _arriving, 0)
	if card.visible:
		_refresh_card()
	if panel_open != "":
		for f in _live:
			f.call()
	if world.tree.size() > 0.0:
		_check_lessons()


func _shade(l: Label) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.85))
	l.add_theme_constant_override("outline_size", 5)
	return l


func _medal(id: String, on: bool, n: int, mark := false) -> void:
	medals[id].b.visible = on
	medals[id].badge.visible = n > 0
	medals[id].badge.text = "!" if mark else str(n)


func blocks_world() -> bool:
	return veil.visible
