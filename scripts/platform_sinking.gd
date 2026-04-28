extends AnimatableBody2D

# Sinks smoothly when the player stands on it; rises back when they leave.
const SINK_SPEED  := 55.0
const RISE_SPEED  := 85.0
const MAX_SINK    := 70.0

var _sink_offset  : float = 0.0
var _player_on    : bool  = false
var _poly         : Polygon2D

func _ready() -> void:
	for child in get_children():
		if child is Polygon2D:
			_poly = child

	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 1

	var detect_shape := RectangleShape2D.new()
	var col_ref : CollisionShape2D
	for child in get_children():
		if child is CollisionShape2D:
			col_ref = child
			break
	if col_ref and col_ref.shape is RectangleShape2D:
		detect_shape.size = Vector2(col_ref.shape.size.x - 4.0, 8.0)
	else:
		detect_shape.size = Vector2(120.0, 8.0)

	var detect_col := CollisionShape2D.new()
	detect_col.shape = detect_shape
	detect_col.position = Vector2(0.0, -12.0)
	area.add_child(detect_col)
	add_child(area)

	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body is CharacterBody2D:
		_player_on = true

func _on_body_exited(body: Node) -> void:
	if body is CharacterBody2D:
		_player_on = false

func _physics_process(delta: float) -> void:
	var prev := _sink_offset
	if _player_on:
		_sink_offset = minf(_sink_offset + SINK_SPEED * delta, MAX_SINK)
	else:
		_sink_offset = maxf(_sink_offset - RISE_SPEED * delta, 0.0)

	var dy := _sink_offset - prev
	if absf(dy) > 0.001:
		move_and_collide(Vector2(0.0, dy))

	# Subtle color shift while sinking
	if _poly:
		var t := _sink_offset / MAX_SINK
		_poly.color = Color(0.9, 0.6 - t * 0.25, 0.15)
