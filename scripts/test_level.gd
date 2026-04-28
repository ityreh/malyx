extends Node2D

# Collision layers:
#   1 = solid (floor, walls, normal platforms)
#   2 = one-way pass-through platforms (player can crash-through)
# Player collision mask = 3 (sees both layers).

const COLOR_NORMAL  := Color(0.35, 0.38, 0.45)
const COLOR_FRAGILE := Color(0.85, 0.35, 0.35)
const COLOR_SINKING := Color(0.90, 0.60, 0.15)
const COLOR_SOLID   := Color(0.25, 0.27, 0.32)
const COLOR_BG      := Color(0.08, 0.08, 0.12)

func _ready() -> void:
	_make_background()
	_build_level()
	_create_player()
	_add_hud()

# ── Background ────────────────────────────────────────────────────────────────

func _make_background() -> void:
	var bg := ColorRect.new()
	bg.color = COLOR_BG
	bg.size = Vector2(1280, 1280)
	bg.position = Vector2(-640, -900)
	bg.z_index = -10
	add_child(bg)

# ── Level layout ─────────────────────────────────────────────────────────────
#
# Y increases downward. Player spawn is at (0, 0). Floor at y = 350.
# Platforms ascend upward (negative y).
#
#  y = -820  ─ goal platform (wide, solid)
#  y = -680  ─ normal platforms
#  y = -530  ─ platform + sinking platform
#  y = -400  ─ fragile platform + normal
#  y = -270  ─ normal platforms
#  y = -140  ─ starting cluster
#  y =    0  ─ spawn platform
#  y =  350  ─ main floor
#
# Wall-jump corridor:  x = -500 to x = -200  between y = -680 and y = -200

func _build_level() -> void:
	# Main floor (solid, full width)
	_solid(0, 350, 1280, 24)

	# Solid world boundaries (keep player in bounds)
	_solid(-680, -400, 24, 1600)   # left wall
	_solid( 680, -400, 24, 1600)   # right wall

	# ── Spawn cluster (y = 0 area) ──────────────────────────────────────────
	_platform( 0,    0, 200)         # spawn platform (center)
	_platform(-300,  -60, 160)
	_platform( 280,  -80, 140)

	# ── Lower middle (y = -140) ──────────────────────────────────────────────
	_platform(-180, -140, 180)
	_platform( 160, -160, 160)

	# ── Wall-jump corridor entrance platform ─────────────────────────────────
	_platform(-420, -220, 180)      # leads player to the left corridor wall

	# Wall-jump corridor: two parallel wall segments
	_solid(-510, -520, 20, 360)     # left corridor wall
	_solid(-230, -520, 20, 360)     # right corridor wall
	_platform(-510, -560, 300)      # exit platform above corridor (one-way)

	# ── Mid section (y = -270) ───────────────────────────────────────────────
	_platform( 60,  -270, 180)
	_platform( 300, -290, 150)

	# ── Fragile and normal (y = -400) ────────────────────────────────────────
	_platform( 180, -400, 160)
	_platform_fragile(-80, -380, 160)

	# ── Sinking (y = -530) ───────────────────────────────────────────────────
	_platform_sinking( 60,  -520, 180)
	_platform(         300, -540, 140)
	_platform(        -300, -510, 160)

	# ── Upper section (y = -680) ─────────────────────────────────────────────
	_platform(-160, -680, 200)
	_platform( 120, -660, 180)
	_platform_fragile( 350, -700, 140)
	_platform_sinking(-380, -640, 160)

	# ── Goal platform (y = -820) ─────────────────────────────────────────────
	_goal_platform(0, -820, 360)

# ── Factory helpers ──────────────────────────────────────────────────────────

func _solid(cx: float, cy: float, w: float, h: float) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask  = 0
	_attach_shape(body, w, h, false)
	_attach_poly(body, w, h, COLOR_SOLID)
	body.position = Vector2(cx, cy)
	add_child(body)
	return body

func _platform(cx: float, cy: float, w: float, h: float = 14.0) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 2  # one-way layer
	body.collision_mask  = 0
	_attach_shape(body, w, h, true)
	_attach_poly(body, w, h, COLOR_NORMAL)
	body.position = Vector2(cx, cy)
	add_child(body)
	return body

func _platform_fragile(cx: float, cy: float, w: float, h: float = 14.0) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.set_script(preload("res://scripts/platform_fragile.gd"))
	body.collision_layer = 2
	body.collision_mask  = 0
	_attach_shape(body, w, h, true)
	_attach_poly(body, w, h, COLOR_FRAGILE)
	body.position = Vector2(cx, cy)
	add_child(body)
	return body

func _platform_sinking(cx: float, cy: float, w: float, h: float = 14.0) -> AnimatableBody2D:
	var body := AnimatableBody2D.new()
	body.set_script(preload("res://scripts/platform_sinking.gd"))
	body.collision_layer = 2
	body.collision_mask  = 0
	body.sync_to_physics = true
	_attach_shape(body, w, h, true)
	_attach_poly(body, w, h, COLOR_SINKING)
	body.position = Vector2(cx, cy)
	add_child(body)
	return body

func _goal_platform(cx: float, cy: float, w: float) -> void:
	var body := _solid(cx, cy, w, 14)
	# Gold color marks the goal
	for child in body.get_children():
		if child is Polygon2D:
			child.color = Color(1.0, 0.8, 0.2)

func _attach_shape(body: Node, w: float, h: float, one_way: bool) -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(w, h)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.one_way_collision = one_way
	body.add_child(col)

func _attach_poly(body: Node, w: float, h: float, color: Color) -> void:
	var poly := Polygon2D.new()
	var hw := w * 0.5
	var hh := h * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-hw, -hh), Vector2(hw, -hh),
		Vector2(hw,  hh),  Vector2(-hw, hh),
	])
	poly.color = color
	body.add_child(poly)

# ── Player ────────────────────────────────────────────────────────────────────

func _create_player() -> void:
	var player := CharacterBody2D.new()
	player.set_script(preload("res://scripts/player.gd"))
	player.name = "Player"
	player.collision_layer = 1
	player.collision_mask  = 3  # solid (1) + one-way platforms (2)

	# Collision capsule (matches the drawn 18×28 body)
	var shape := CapsuleShape2D.new()
	shape.radius = 8.0
	shape.height = 12.0
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -14)
	player.add_child(col)

	# Camera
	var cam := Camera2D.new()
	cam.set_script(preload("res://scripts/camera_controller.gd"))
	cam.name = "Camera"
	cam.limit_top    = -1100
	cam.limit_bottom =  500
	cam.limit_left   = -700
	cam.limit_right  =  700
	player.add_child(cam)

	player.position = Vector2(0, -30)  # just above spawn platform
	add_child(player)

# ── HUD ───────────────────────────────────────────────────────────────────────

func _add_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	add_child(canvas)

	var label := Label.new()
	label.name = "ControlsLabel"
	label.text = (
		"A/D — move    W/Space — jump (×2)    Shift — dash\n"
		+ "S (on platform) — crash through    Wall-slide: push into wall"
	)
	label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8, 0.7))
	label.position = Vector2(12, 8)
	canvas.add_child(label)

	var combo_label := Label.new()
	combo_label.name = "ComboLabel"
	combo_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	combo_label.position = Vector2(12, 48)
	canvas.add_child(combo_label)

func _process(_delta: float) -> void:
	var player := get_node_or_null("Player")
	var hud    := get_node_or_null("HUD")
	if not player or not hud:
		return
	var combo_label := hud.get_node_or_null("ComboLabel") as Label
	if combo_label:
		var combo : int = player.get("jump_combo")
		combo_label.text = "Jump combo: %d" % combo if combo > 0 else ""
