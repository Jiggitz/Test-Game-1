extends Node
## Autoload. Owns the running Sim, saving, the Long Tick and the frame-rate cap.

const SAVE := "user://orchard.json"
const BACKUP := "user://orchard.backup.json"
const SETTINGS := "user://settings.json"
const SAVE_EVERY := 20.0

signal focus_changed(focused: bool)

var balance: Dictionary
var text: Dictionary
var sim: Sim
var sfx: Sfx
var settings := {"quality": 2, "volume": 0.7, "music": true, "fps": 60, "fullscreen": false}
var report: Dictionary = {}     ## what the Long Tick made, shown once by the HUD
var focused := true
var args: Dictionary = {}       ## --key=value after "--", for tests and screenshots
var no_save := false

var _save_t := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.trim_prefix("--").split("=", true, 1)
		args[p[0]] = p[1] if p.size() > 1 else "1"
	balance = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	text = JSON.parse_string(FileAccess.get_file_as_string("res://data/text.json"))
	var st := _read(SETTINGS)
	for k in st:
		settings[k] = st[k]
	sfx = Sfx.new()
	add_child(sfx)
	no_save = args.has("shot") or args.has("test")
	start(_read(args.old) if no_save and args.has("old") else ({} if no_save else _load()))
	apply_settings()


func start(saved: Dictionary) -> void:
	sim = Sim.new(balance, saved)
	report = {}
	var gone := Time.get_unix_time_from_system() - float(sim.s.saved_at)
	if sim.begun() and float(sim.s.saved_at) > 0.0 and gone > 60.0:
		report = sim.long_tick(gone, float(sim.tp.offline))
		report.gone = gone


func _process(dt: float) -> void:
	# The tree waits until the Ledger is signed and Pim has had an answer.
	if not sim.begun():
		return
	# A hitch or a sleeping laptop becomes a short catch-up, never a lost minute.
	if dt > 1.0:
		sim.long_tick(dt)
	else:
		sim.tick(dt)
	_save_t += dt
	if _save_t >= SAVE_EVERY:
		_save_t = 0.0
		save()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			focused = false
			_cap()
			save()
			focus_changed.emit(false)
		NOTIFICATION_APPLICATION_FOCUS_IN:
			focused = true
			_cap()
			focus_changed.emit(true)
		NOTIFICATION_WM_CLOSE_REQUEST:
			quit()


func quit() -> void:
	save()
	get_tree().quit()


func _cap() -> void:
	if args.has("shot"):
		return
	if focused:
		Engine.max_fps = int(settings.fps)
	else:
		var tiny := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED
		Engine.max_fps = 4 if tiny else 10
	if sfx:
		sfx.quiet = not focused


func apply_settings() -> void:
	sfx.volume = float(settings.volume)
	sfx.music = bool(settings.music)
	_cap()
	if not args.has("shot"):
		var full := bool(settings.fullscreen)
		var mode := DisplayServer.window_get_mode()
		if full and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not full and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	if not no_save:
		_write(SETTINGS, settings)


func save() -> void:
	if no_save or sim == null:
		return
	sim.s.saved_at = Time.get_unix_time_from_system()
	if FileAccess.file_exists(SAVE) and not _read(SAVE).is_empty():
		DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE), ProjectSettings.globalize_path(BACKUP))
	_write(SAVE, sim.s)


func start_over() -> void:
	# The old orchard is kept beside the new one, just in case.
	save()
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE), ProjectSettings.globalize_path("user://orchard.before-%s.json" % stamp))
	start({})
	save()
	get_tree().reload_current_scene()


func _load() -> Dictionary:
	var d := _read(SAVE)
	return d if not d.is_empty() else _read(BACKUP)


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


func _write(path: String, d: Dictionary) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Could not save to " + path)
		return
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
