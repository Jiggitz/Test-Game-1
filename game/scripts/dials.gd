class_name Dial
extends Control
## The round brass instruments: the Pocket Watch, the Year dial, the Movement.

const BRASS := Color(0.86, 0.66, 0.28)
const BRASS_HI := Color(0.98, 0.86, 0.52)
const BRASS_LO := Color(0.48, 0.32, 0.12)
const INK := Color(0.16, 0.10, 0.04)
const TEAL := Color(0.25, 0.78, 0.65)

var mode := "watch"
var a := 0.0       ## watch: progress to the next Chime; year: progress through the season
var b := 0.0       ## watch: Craft toward the next Keeper Level
var season := 0
var flash := 0.0
var skills: Array = []
var ranks: Dictionary = {}
var _shown := 0.0
var _t := 0.0


func _process(dt: float) -> void:
	_t += dt
	flash = maxf(0.0, flash - dt * 0.7)
	_shown = lerpf(_shown, a, 1.0 - exp(-dt * 5.0)) if a >= _shown - 0.02 else move_toward(_shown, a, dt * 2.0)
	queue_redraw()


func _bezel(c: Vector2, r: float) -> void:
	draw_circle(c + Vector2(0, r * 0.05), r * 1.04, Color(0, 0, 0, 0.35))
	draw_circle(c, r, BRASS_LO)
	draw_circle(c, r * 0.985, BRASS)
	draw_arc(c, r * 0.94, PI * 0.95, PI * 1.75, 40, BRASS_HI, r * 0.05, true)
	draw_arc(c, r * 0.88, 0, TAU, 64, BRASS_LO, r * 0.02, true)


func _hand(c: Vector2, ang: float, ln: float, w: float) -> void:
	var d := Vector2(sin(ang), -cos(ang))
	var n := Vector2(-d.y, d.x)
	draw_colored_polygon(PackedVector2Array([c + d * ln, c + n * w + d * ln * 0.3, c - d * ln * 0.22, c - n * w + d * ln * 0.3]), INK)


func _draw() -> void:
	var r := minf(size.x, size.y) * 0.46
	var c := size * 0.5 + Vector2(0, r * 0.04)
	match mode:
		"watch": _draw_watch(c, r)
		"year": _draw_year(c, r)
		"movement": _draw_movement(c, r)


func _draw_watch(c: Vector2, r: float) -> void:
	draw_rect(Rect2(c.x - r * 0.1, c.y - r * 1.12, r * 0.2, r * 0.2), BRASS)
	draw_arc(c - Vector2(0, r * 1.06), r * 0.16, PI, TAU, 14, BRASS_HI, r * 0.05, true)
	_bezel(c, r)
	if flash > 0.0:
		draw_circle(c, r * (1.0 + 0.25 * (1.0 - flash)), Color(1.0, 0.85, 0.4, flash * 0.35))
	draw_circle(c, r * 0.8, Color(0.96, 0.92, 0.80))
	draw_arc(c, r * 0.86, -PI / 2, -PI / 2 + TAU * clampf(b, 0.001, 1.0), 64, TEAL, r * 0.09, true)
	if _shown > 0.005:
		var fan := PackedVector2Array([c])
		var n := maxi(2, int(40 * _shown))
		for i in n + 1:
			var ang := TAU * _shown * i / n
			fan.append(c + Vector2(sin(ang), -cos(ang)) * r * 0.66)
		if n >= 2:
			draw_colored_polygon(fan, Color(0.89, 0.70, 0.29, 0.38))
	for i in 12:
		var ang := TAU * i / 12.0
		var d := Vector2(sin(ang), -cos(ang))
		draw_line(c + d * r * (0.62 if i % 3 == 0 else 0.69), c + d * r * 0.76, INK, r * (0.045 if i % 3 == 0 else 0.025), true)
	_hand(c, TAU * _shown + sin(_t * TAU) * 0.008, r * 0.62, r * 0.055)
	draw_circle(c, r * 0.08, BRASS_LO)
	draw_circle(c, r * 0.05, BRASS_HI)


func _draw_year(c: Vector2, r: float) -> void:
	var cols := [Color(0.95, 0.66, 0.76), Color(0.46, 0.70, 0.36), Color(0.90, 0.52, 0.20), Color(0.62, 0.80, 0.95)]
	_bezel(c, r)
	for i in 4:
		var fan := PackedVector2Array([c])
		for k in 13:
			var ang := TAU * (i + k / 12.0) / 4.0
			fan.append(c + Vector2(sin(ang), -cos(ang)) * r * 0.82)
		draw_colored_polygon(fan, cols[i] if i == season else cols[i].darkened(0.5))
	draw_arc(c, r * 0.82, 0, TAU, 48, BRASS_LO, r * 0.04, true)
	_hand(c, TAU * (season + a) / 4.0, r * 0.72, r * 0.07)
	draw_circle(c, r * 0.1, BRASS)


func slot_pos(i: int) -> Vector2:
	var r := minf(size.x, size.y) * 0.46
	var c := size * 0.5 + Vector2(0, r * 0.04)
	var ang := TAU * (i / 2) / 4.0 + PI / 4 + (-0.34 if i % 2 == 0 else 0.34)
	return c + Vector2(sin(ang), -cos(ang)) * r * 0.62


func _draw_movement(c: Vector2, r: float) -> void:
	_bezel(c, r)
	draw_circle(c, r * 0.86, Color(0.10, 0.065, 0.035))
	draw_arc(c, r * 0.78, 0, TAU, 72, Color(0.86, 0.66, 0.28, 0.3), 1.5, true)
	var cols := [Color(0.90, 0.69, 0.30), Color(0.48, 0.80, 0.50), Color(0.45, 0.86, 0.75), Color(0.62, 0.78, 0.98)]
	_wheel(c, r * 0.24, 14, _t * 0.3, BRASS)
	for i in skills.size():
		var p := slot_pos(i)
		var n := int(ranks.get(skills[i].id, 0))
		var on := n > 0
		var col: Color = cols[i / 2]
		draw_line(c + (p - c).normalized() * r * 0.26, p, col if on else Color(0.4, 0.3, 0.18), 3.0 if on else 1.5, true)
		_wheel(p, r * 0.15, 10, _t * (0.8 if i % 2 == 0 else -0.8) * n * 0.5, BRASS if on else Color(0.34, 0.25, 0.14))
		draw_circle(p, r * 0.065, col if on else Color(0.08, 0.05, 0.03))
		if on:
			draw_circle(p + Vector2(-r * 0.02, -r * 0.02), r * 0.02, Color(1, 1, 1, 0.8))
		var most := int(skills[i].ranks)
		for k in most:
			var ang := -PI / 2 + (k - (most - 1) / 2.0) * 0.42 + PI
			draw_circle(p + Vector2(cos(ang), sin(ang)) * r * 0.195, r * 0.018, col if k < n else Color(0.4, 0.32, 0.2))


func _wheel(c: Vector2, r: float, teeth: int, rot: float, col: Color) -> void:
	var p := PackedVector2Array()
	for i in teeth * 4:
		var ang := TAU * i / (teeth * 4) + rot
		p.append(c + Vector2(cos(ang), sin(ang)) * (r if i % 4 == 1 or i % 4 == 2 else r * 0.84))
	draw_colored_polygon(p, col)
	draw_arc(c, r * 0.6, 0, TAU, 24, col.darkened(0.4), r * 0.1, true)
	draw_circle(c, r * 0.22, col.darkened(0.55))
