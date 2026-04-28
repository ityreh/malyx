extends Node

func _ready() -> void:
	_map("move_left",  [KEY_A, KEY_LEFT])
	_map("move_right", [KEY_D, KEY_RIGHT])
	_map("jump",       [KEY_W, KEY_UP, KEY_SPACE])
	_map("dash",       [KEY_SHIFT])
	_map("crouch",     [KEY_S, KEY_DOWN])

func _map(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)
