extends CharacterBody2D

# ── Movement ────────────────────────────────────────────────────────────────
const SPEED_MAX        := 280.0
const ACCELERATION     := 1400.0
const DECELERATION     := 1000.0
const AIR_ACCEL        := 900.0
const AIR_DECEL        := 400.0

# ── Jump ─────────────────────────────────────────────────────────────────────
const JUMP_VEL         := -540.0
const GRAVITY          := 1400.0
const FALL_MULTIPLIER  := 1.6   # fall faster than rise
const MAX_FALL         := 900.0
const JUMPS_MAX        := 2
const COYOTE_TIME      := 0.12  # grace window after walking off ledge
const JUMP_BUFFER      := 0.12  # accept jump input slightly early

# ── Wall ─────────────────────────────────────────────────────────────────────
const WALL_SLIDE_SPEED := 80.0  # max fall speed while sliding
const WALL_JUMP_X      := 260.0
const WALL_JUMP_Y      := -510.0
const WALL_JUMP_LOCK   := 0.18  # seconds of forced horizontal momentum post wall-jump

# ── Dash ─────────────────────────────────────────────────────────────────────
const DASH_SPEED       := 680.0
const DASH_DURATION    := 0.13
const DASH_COOLDOWN    := 0.75
const DASH_AIR_CHARGES := 1

# ── State ────────────────────────────────────────────────────────────────────
var jumps_left         : int   = JUMPS_MAX
var coyote_timer       : float = 0.0
var jump_buffer_timer  : float = 0.0
var is_wall_sliding    : bool  = false
var wall_normal        : Vector2 = Vector2.ZERO
var wall_jump_timer    : float = 0.0
var is_dashing         : bool  = false
var dash_timer         : float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_vel           : Vector2 = Vector2.ZERO
var dash_air_charges   : int   = DASH_AIR_CHARGES
var facing_dir         : float = 1.0
var was_on_floor       : bool  = false
var prev_vel_y         : float = 0.0

# combo: counts consecutive airborne jumps since last floor contact
var jump_combo         : int   = 0

signal landed(impact: float)
signal jumped
signal wall_jumped
signal dashed

# ── Draw ─────────────────────────────────────────────────────────────────────

func _draw() -> void:
	var body_color := Color(0.35, 0.55, 1.0) if not is_dashing else Color(0.8, 0.9, 1.0)
	if is_wall_sliding:
		body_color = Color(0.55, 0.35, 1.0)
	# Body rectangle (18×28, origin at feet)
	draw_rect(Rect2(-9, -28, 18, 28), body_color)
	# Eye indicating facing direction
	var eye_x := 4.0 * facing_dir
	draw_circle(Vector2(eye_x, -20), 3.0, Color.WHITE)
	# Dash cooldown arc (thin ring below feet)
	if dash_cooldown_timer > 0.0:
		var t := dash_cooldown_timer / DASH_COOLDOWN
		draw_arc(Vector2(0, 2), 11, 0, TAU * (1.0 - t), 16, Color(0.6, 0.9, 1.0, 0.7), 2.0)

# ── Input ─────────────────────────────────────────────────────────────────────

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER
	if event.is_action_pressed("dash"):
		_try_dash()
	if event.is_action_pressed("crouch") and is_on_floor():
		_crash_through()

# ── Physics ───────────────────────────────────────────────────────────────────

func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()

	_tick_timers(delta, on_floor)
	_update_wall_slide(on_floor)

	if is_dashing:
		_process_dash(delta)
	else:
		_apply_gravity(delta, on_floor)
		_apply_horizontal(delta, on_floor)

	if jump_buffer_timer > 0.0:
		_try_jump(on_floor)

	_handle_floor_transition(on_floor)

	prev_vel_y = velocity.y
	was_on_floor = on_floor
	queue_redraw()
	move_and_slide()

func _tick_timers(delta: float, on_floor: bool) -> void:
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta
	if wall_jump_timer > 0.0:
		wall_jump_timer -= delta
	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta

	if on_floor:
		coyote_timer = 0.0
	elif was_on_floor and velocity.y >= 0.0:
		# just left the floor without jumping → start coyote window
		coyote_timer = COYOTE_TIME
	elif coyote_timer > 0.0:
		coyote_timer -= delta

func _apply_gravity(delta: float, on_floor: bool) -> void:
	if on_floor:
		if velocity.y > 0.0:
			velocity.y = 0.0
		return

	var grav := GRAVITY
	if velocity.y > 0.0:
		grav *= FALL_MULTIPLIER
	elif not Input.is_action_pressed("jump") and velocity.y < 0.0:
		# releasing jump cuts the rise (variable jump height)
		grav *= 1.4

	if is_wall_sliding:
		velocity.y = move_toward(velocity.y, WALL_SLIDE_SPEED, grav * delta)
	else:
		velocity.y = minf(velocity.y + grav * delta, MAX_FALL)

func _apply_horizontal(delta: float, on_floor: bool) -> void:
	if wall_jump_timer > 0.0:
		return  # preserve wall-jump momentum

	var input_x := Input.get_axis("move_left", "move_right")
	if input_x != 0.0:
		var accel := ACCELERATION if on_floor else AIR_ACCEL
		velocity.x = move_toward(velocity.x, input_x * SPEED_MAX, accel * delta)
		facing_dir = signf(input_x)
	else:
		var decel := DECELERATION if on_floor else AIR_DECEL
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)

func _update_wall_slide(on_floor: bool) -> void:
	is_wall_sliding = false
	wall_normal = Vector2.ZERO

	if on_floor or is_dashing or not is_on_wall():
		return

	var wn := get_wall_normal()
	var input_x := Input.get_axis("move_left", "move_right")
	# pressing into the wall: input direction is opposite to normal direction
	if input_x != 0.0 and signf(input_x) != signf(wn.x):
		is_wall_sliding = true
		wall_normal = wn

func _try_jump(on_floor: bool) -> void:
	var can_coyote := coyote_timer > 0.0

	if is_on_wall() and not on_floor and wall_jump_timer <= 0.0:
		var wn := get_wall_normal()
		velocity.x = wn.x * WALL_JUMP_X
		velocity.y = WALL_JUMP_Y
		wall_jump_timer = WALL_JUMP_LOCK
		is_wall_sliding = false
		jump_buffer_timer = 0.0
		jumps_left = JUMPS_MAX - 1
		jump_combo += 1
		wall_jumped.emit()
	elif on_floor or can_coyote:
		velocity.y = JUMP_VEL
		jumps_left = JUMPS_MAX - 1
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		jump_combo += 1
		jumped.emit()
	elif jumps_left > 0:
		velocity.y = JUMP_VEL * 0.88  # double jump is slightly weaker
		jumps_left -= 1
		jump_buffer_timer = 0.0
		jump_combo += 1
		jumped.emit()

func _try_dash() -> void:
	if is_dashing or dash_cooldown_timer > 0.0:
		return
	if not is_on_floor() and dash_air_charges <= 0:
		return

	var input_x := Input.get_axis("move_left", "move_right")
	var dir := input_x if input_x != 0.0 else facing_dir

	is_dashing = true
	dash_timer = DASH_DURATION
	dash_cooldown_timer = DASH_COOLDOWN
	dash_vel = Vector2(dir * DASH_SPEED, 0.0)
	velocity = dash_vel

	if not is_on_floor():
		dash_air_charges -= 1
	dashed.emit()

func _process_dash(delta: float) -> void:
	dash_timer -= delta
	velocity = dash_vel
	if dash_timer <= 0.0:
		is_dashing = false
		velocity = Vector2(dash_vel.x * 0.35, 0.0)  # bleed momentum out of dash

# One-way platforms are on collision layer 2. Temporarily disable that layer
# so the player falls through, then re-enable.
func _crash_through() -> void:
	set_collision_mask_value(2, false)
	position.y += 3.0
	get_tree().create_timer(0.28).timeout.connect(func():
		set_collision_mask_value(2, true)
	)

func _handle_floor_transition(on_floor: bool) -> void:
	if on_floor and not was_on_floor:
		var impact := absf(prev_vel_y)
		if impact > 80.0:
			landed.emit(impact)
		jump_combo = 0
		jumps_left = JUMPS_MAX
		dash_air_charges = DASH_AIR_CHARGES
		is_wall_sliding = false
