extends StaticBody2D

# Breaks BREAK_DELAY seconds after player first lands on it; respawns after RESPAWN_TIME.
const BREAK_DELAY   := 1.0
const RESPAWN_TIME  := 5.0

var _break_timer  : float = -1.0
var _poly         : Polygon2D
var _col          : CollisionShape2D
var _base_color   := Color(0.85, 0.35, 0.35)

func _ready() -> void:
	for child in get_children():
		if child is Polygon2D:
			_poly = child
		if child is CollisionShape2D:
			_col = child

	# Detect area just above the platform surface to know when player is standing on it
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 1  # player is on layer 1

	var detect_shape := RectangleShape2D.new()
	if _col and _col.shape is RectangleShape2D:
		detect_shape.size = Vector2(_col.shape.size.x - 4.0, 8.0)
	else:
		detect_shape.size = Vector2(120.0, 8.0)

	var detect_col := CollisionShape2D.new()
	detect_col.shape = detect_shape
	detect_col.position = Vector2(0.0, -12.0)  # just above the platform top
	area.add_child(detect_col)
	add_child(area)

	area.body_entered.connect(_on_player_enter)

func _on_player_enter(body: Node) -> void:
	if body is CharacterBody2D and _break_timer < 0.0:
		_break_timer = BREAK_DELAY

func _physics_process(delta: float) -> void:
	if _break_timer < 0.0:
		return

	_break_timer -= delta

	# Pulse red as it counts down
	if _poly:
		var t := clampf(1.0 - _break_timer / BREAK_DELAY, 0.0, 1.0)
		_poly.color = _base_color.lerp(Color(1.0, 0.15, 0.15), t)

	if _break_timer <= 0.0:
		_shatter()

func _shatter() -> void:
	visible = false
	if _col:
		_col.set_deferred("disabled", true)
	get_tree().create_timer(RESPAWN_TIME).timeout.connect(_respawn)

func _respawn() -> void:
	visible = true
	if _col:
		_col.disabled = false
	_break_timer = -1.0
	if _poly:
		_poly.color = _base_color
