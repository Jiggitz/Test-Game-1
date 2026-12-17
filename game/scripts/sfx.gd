class_name Sfx
extends Node
## Placeholder sound, synthesised at start-up: ticks, chimes and a slow music box.

const SCALES := {
	"spring": [0, 2, 4, 7, 9, 12, 14, 16], "summer": [0, 4, 5, 7, 11, 12, 16, 17],
	"autumn": [0, 3, 5, 7, 10, 12, 15, 17], "winter": [0, 2, 3, 7, 8, 12, 14, 15],
}

const BUSES: Array[String] = ["Music", "Effects", "Ambience", "Interface"]

var season := "spring"

var _pool: Array[AudioStreamPlayer] = []
var _i := 0
var _clips: Dictionary = {}
var _next := 2.0
var _step := 0
var _last := 3


func _ready() -> void:
	for b in BUSES:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for k in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_clips.tick = _make(0.05, func(t: float) -> float: return sin(t * TAU * 2300.0) * exp(-t * 130.0) * 0.5 + randf_range(-1, 1) * exp(-t * 400.0) * 0.4)
	_clips.wind = _make(0.16, func(t: float) -> float: return (sin(t * TAU * 900.0) + randf_range(-0.6, 0.6)) * exp(-fmod(t, 0.04) * 120.0) * exp(-t * 12.0) * 0.5)
	_clips.note = _make(1.8, func(t: float) -> float: return (sin(t * TAU * 523.25) + 0.45 * sin(t * TAU * 523.25 * 3.01) * exp(-t * 7.0) + 0.2 * sin(t * TAU * 523.25 * 5.4) * exp(-t * 14.0)) * exp(-t * 3.2) * 0.4)
	_clips.thud = _make(0.3, func(t: float) -> float: return sin(t * TAU * (150.0 - t * 200.0)) * exp(-t * 16.0) * 0.8)
	_clips.brush = _make(0.4, func(t: float) -> float: return randf_range(-1, 1) * sin(t / 0.4 * PI) * 0.22)
	_clips.click = _make(0.06, func(t: float) -> float: return (sin(t * TAU * 1500.0) + 0.5 * sin(t * TAU * 2700.0)) * exp(-t * 90.0) * 0.4)
	_wind()


## A quiet breath of wind against the glass, looping for as long as the game runs.
func _wind() -> void:
	var rate := 11025
	var n := rate * 6
	var low := 0.0
	var lower := 0.0
	var raw := PackedFloat32Array()
	raw.resize(n + rate)
	for i in n + rate:
		low += (randf_range(-1.0, 1.0) - low) * 0.06
		lower += (low - lower) * 0.12
		raw[i] = lower * 2.6
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var v := raw[i]
		if i < rate:
			# The last second fades under the first, so the loop has no seam.
			var k := float(i) / rate
			v = v * sqrt(k) + raw[n + i] * sqrt(1.0 - k)
		data.encode_s16(i * 2, int(clampf(v * (0.75 + 0.25 * sin(TAU * i / n)), -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	var p := AudioStreamPlayer.new()
	p.stream = w
	p.bus = "Ambience"
	p.volume_db = -9.0
	add_child(p)
	p.play()


func _make(sec: float, f: Callable) -> AudioStreamWAV:
	var rate := 22050
	var n := int(sec * rate)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(clampf(f.call(float(i) / rate), -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w


func play(clip: String, gain := 1.0, pitch := 1.0, bus := "Effects") -> void:
	var p := _pool[_i]
	_i = (_i + 1) % _pool.size()
	p.stream = _clips[clip]
	p.volume_db = linear_to_db(gain)
	p.bus = bus
	p.pitch_scale = pitch
	p.play()


func note(semi: int, gain := 0.5, bus := "Effects") -> void:
	play("note", gain, pow(2.0, semi / 12.0), bus)


func tune(semis: Array, gap := 0.13, gain := 0.5) -> void:
	for s: int in semis:
		note(s, gain)
		await get_tree().create_timer(gap).timeout


func _process(dt: float) -> void:
	_next -= dt
	if _next > 0.0:
		return
	# A wandering melody with a low note under each bar.
	var sc: Array = SCALES[season]
	_last = clampi(_last + [-2, -1, -1, 1, 1, 2].pick_random(), 0, sc.size() - 1)
	var slow := 1.5 if season == "winter" else 1.0
	if _step % 8 == 0:
		note(sc[[0, 3, 2, 3][(_step / 8) % 4]] - 12, 0.16, "Music")
	if randf() < 0.72:
		note(sc[_last], randf_range(0.07, 0.15), "Music")
	_step += 1
	_next = 0.48 * slow * (1.0 if randf() < 0.85 else 2.0)
