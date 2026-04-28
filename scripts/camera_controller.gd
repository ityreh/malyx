extends Camera2D

const SHAKE_DECAY    := 8.0    # how quickly shake amplitude falls off
const LOOK_AHEAD_X   := 60.0   # horizontal look-ahead based on speed
const LOOK_AHEAD_Y   := 40.0   # vertical look-ahead (up when rising, down when falling)
const LOOK_SMOOTH    := 6.0    # lerp speed for look-ahead offset

var _shake_strength  : float = 0.0
var _look_offset     : Vector2 = Vector2.ZERO
var _player          : CharacterBody2D

func _ready() -> void:
	_player = get_parent() as CharacterBody2D
	if _player:
		_player.landed.connect(_on_landed)
	position_smoothing_enabled = false  # camera is a child; smoothing done via offset

func _process(delta: float) -> void:
	if not _player:
		return

	# Decay shake
	if _shake_strength > 0.01:
		_shake_strength = lerpf(_shake_strength, 0.0, SHAKE_DECAY * delta)
		offset = Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
	else:
		_shake_strength = 0.0
		offset = Vector2.ZERO

	# Look-ahead: lean camera toward movement direction
	var vel := _player.velocity
	var target_look := Vector2(
		signf(vel.x) * minf(absf(vel.x) / 280.0, 1.0) * LOOK_AHEAD_X,
		clampf(vel.y / 900.0, -1.0, 1.0) * LOOK_AHEAD_Y
	)
	_look_offset = _look_offset.lerp(target_look, LOOK_SMOOTH * delta)
	# Apply only when not shaking so they don't fight
	if _shake_strength < 0.5:
		offset += _look_offset

func _on_landed(impact: float) -> void:
	# Scale shake: light landing = barely perceptible, hard slam = strong
	_shake_strength = clampf(impact / 900.0, 0.0, 1.0) * 10.0
