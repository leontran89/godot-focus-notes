extends Node
## Attach to a plain child Node of the menu scene. Remove before shipping.
const KEYS := {KEY_UP:"up", KEY_DOWN:"down", KEY_LEFT:"left", KEY_RIGHT:"right",
	KEY_TAB:"tab", KEY_SPACE:"space", KEY_ENTER:"enter", KEY_ESCAPE:"escape"}
const LIMIT := 200
@export_range(1, 60) var settle_frames: int = 5
var active := false
var pending := false
var session := 0
var route: Dictionary
var root: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _target() -> String:
	var owner_control := get_viewport().gui_get_focus_owner()
	if not is_instance_valid(root) or root != get_tree().current_scene or not owner_control:
		return ""
	if owner_control is LineEdit or owner_control is TextEdit:
		return ""
	if root != owner_control and not root.is_ancestor_of(owner_control):
		return ""
	return str(root.get_path_to(owner_control))

func _abort(reason: String) -> void:
	active = false
	pending = false
	session += 1
	print("Focus Notes stopped: ", reason, ". No route saved.")

func _input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_F2 and not event.echo:
		get_viewport().set_input_as_handled()
		if active:
			_abort("cancelled")
			return
		root = get_tree().current_scene
		var target := _target()
		if target.is_empty() or not root.scene_file_path.ends_with(".tscn"):
			_abort("start on a focused button in a saved .tscn")
			return
		session += 1
		route = {"scene":root.scene_file_path, "settle":settle_frames, "steps":[{"focus":target}]}
		active = true
		print("Focus Notes started at ", target, ". Tap one key at a time. F4 saves, F2 cancels.")
		return
	if not active:
		return
	if event.echo or pending:
		_abort("wait for each focus result and avoid holding keys")
		return
	if event.keycode == KEY_F4:
		get_viewport().set_input_as_handled()
		if route.steps.size() < 2:
			_abort("empty route")
			return
		var path := "user://focus-%s-%s.json" % [int(Time.get_unix_time_from_system()), Time.get_ticks_usec()]
		if FileAccess.file_exists(path):
			_abort("file already exists")
			return
		var file := FileAccess.open(path, FileAccess.WRITE)
		if not file:
			_abort("cannot write user data")
			return
		file.store_string(JSON.stringify(route, "  "))
		file.flush()
		var status := file.get_error()
		file.close()
		if status != OK:
			active = false
			print("Focus Notes write error. Ignore partial file ", path)
			return
		active = false
		print("Focus Notes saved ", ProjectSettings.globalize_path(path))
		return
	if not KEYS.has(event.keycode) or event.get_modifiers_mask() != 0 or route.steps.size() >= LIMIT:
		_abort("unsupported input or step limit")
		return
	if _target() != route.steps.back().focus:
		_abort("unexpected focus change")
		return
	_sample(KEYS[event.keycode], session)

func _sample(action: String, token: int) -> void:
	pending = true
	for frame in range(settle_frames):
		await get_tree().process_frame
		if token != session:
			return
	pending = false
	var target := _target()
	if target.is_empty():
		_abort("step %d after %s from %s lost focus or left supported controls" % [route.steps.size(), action, route.steps.back().focus])
		return
	route.steps.append({"key":action,"focus":target})
	print("Focus Notes ", route.steps.size()-1, " ", action, " -> ", target)
