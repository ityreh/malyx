extends Control

# ---------------------------------------------------------------------------
# Placeholder save data — real save system TBD
# ---------------------------------------------------------------------------
var _save := {
	has_save = true,
	vessel_name = "ASHKEEPER",
	vessel_class = "ECHO",
	level = 17,
	deepest_floor = 23,
	max_floor = 100,
	deaths = 47,
	relics = 12,
	run_time = "1:42:08",
	echoes = 3841,
}

# ---------------------------------------------------------------------------
# @onready references (unique-named nodes via %)
# ---------------------------------------------------------------------------
@onready var _menu_stack:      VBoxContainer  = %MenuStack
@onready var _char_name:       Label          = %CharName
@onready var _char_sub:        Label          = %CharSub
@onready var _active_tag:      Label          = %ActiveTag
@onready var _floor_label:     Label          = %FloorLabel
@onready var _run_progress:    ProgressBar    = %RunProgressBar
@onready var _stat_deaths:     Label          = %StatDeaths
@onready var _stat_relics:     Label          = %StatRelics
@onready var _stat_run_time:   Label          = %StatRunTime
@onready var _stat_echoes:     Label          = %StatEchoes
@onready var _portrait:        Control        = %Portrait
@onready var _window_slit_1:   ColorRect      = %WindowSlit1
@onready var _window_slit_2:   ColorRect      = %WindowSlit2
@onready var _ash_particles:   GPUParticles2D = %AshParticles
@onready var _ember_particles: GPUParticles2D = %EmberParticles
@onready var _character_card:  PanelContainer = %CharacterCard

# Menu item data: [label_text, action_id, is_primary]
const _MENU_ITEMS := [
	["NEW RUN",      "new_run",      true],
	["CHARACTER",    "character",    false],
	["BESTIARY",     "bestiary",     false],
	["ACHIEVEMENTS", "achievements", false],
	["SETTINGS",     "settings",     false],
	["QUIT",         "quit",         false],
]

var _menu_nodes: Array[MenuItem] = []
var _focused_index: int = 0

const _CINZEL_PATH := "res://fonts/Cinzel-SemiBold.ttf"
const _MONO_PATH   := "res://fonts/JetBrainsMono-Regular.ttf"


func _ready() -> void:
	_build_menu_items()
	_bind_save_data()
	_setup_particles()
	_style_character_card()
	_style_progress_bar()
	_apply_title_styles()

	# Focus first item after one frame so the scene tree is fully ready
	call_deferred("_focus_item", 0)


func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0

	# Window slit flicker (sine oscillation matching design timings)
	if _window_slit_1:
		_window_slit_1.modulate.a = lerp(0.3, 0.85, sin(t * TAU / 4.2) * 0.5 + 0.5)
	if _window_slit_2:
		_window_slit_2.modulate.a = lerp(0.2, 0.6, sin(t * TAU / 5.6 + 1.0) * 0.5 + 0.5)

	# Portrait breathing (±1.5px, 4.5s) — TODO: move Portrait outside VBoxContainer
	# so the container's layout pass doesn't override the position each frame.


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_down"):
		_focus_item((_focused_index + 1) % _menu_nodes.size())
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_focus_item((_focused_index - 1 + _menu_nodes.size()) % _menu_nodes.size())
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		if _focused_index >= 0 and _focused_index < _menu_nodes.size():
			_menu_nodes[_focused_index].emit_signal("pressed")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		# Focus Quit from any position
		var quit_idx := _find_action_index("quit")
		if quit_idx >= 0:
			_focus_item(quit_idx)
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------------------
# Menu construction
# ---------------------------------------------------------------------------

func _build_menu_items() -> void:
	var scene := load("res://scenes/menu/MenuItem.tscn") as PackedScene
	if not scene:
		push_error("MainMenu: cannot load MenuItem.tscn")
		return

	for entry in _MENU_ITEMS:
		var item: MenuItem = scene.instantiate()
		item.setup(entry[0], entry[2])
		_menu_stack.add_child(item)
		item.pressed.connect(_on_menu_item_pressed.bind(entry[1]))
		_menu_nodes.append(item)


func _focus_item(idx: int) -> void:
	if idx < 0 or idx >= _menu_nodes.size():
		return
	_focused_index = idx
	_menu_nodes[idx].grab_focus()


func _find_action_index(action_id: String) -> int:
	for i in range(_MENU_ITEMS.size()):
		if _MENU_ITEMS[i][1] == action_id:
			return i
	return -1


# ---------------------------------------------------------------------------
# Menu actions
# ---------------------------------------------------------------------------

func _on_menu_item_pressed(action_id: String) -> void:
	match action_id:
		"new_run":
			_action_new_run()
		"character":
			_action_character()
		"bestiary":
			_action_bestiary()
		"achievements":
			_action_achievements()
		"settings":
			_action_settings()
		"quit":
			_action_quit()


func _action_new_run() -> void:
	# TODO: transition to floor select / run start
	print("MainMenu: new_run")


func _action_character() -> void:
	# TODO: open character screen
	print("MainMenu: character")


func _action_bestiary() -> void:
	# TODO: open bestiary
	print("MainMenu: bestiary")


func _action_achievements() -> void:
	# TODO: open achievements
	print("MainMenu: achievements")


func _action_settings() -> void:
	# TODO: open settings
	print("MainMenu: settings")


func _action_quit() -> void:
	get_tree().quit()


# ---------------------------------------------------------------------------
# Save data binding
# ---------------------------------------------------------------------------

func _bind_save_data() -> void:
	if not _save.has_save:
		# No save — show "begin" state
		if _char_name:
			_char_name.text = "—"
		if _char_sub:
			_char_sub.text = "NO VESSEL FOUND"
		if _active_tag:
			_active_tag.visible = false
		return

	if _char_name:
		_char_name.text = _save.vessel_name
	if _char_sub:
		_char_sub.text = "%s · LV %d" % [_save.vessel_class, _save.level]
	if _active_tag:
		_active_tag.visible = true
	if _floor_label:
		_floor_label.text = "FLOOR %d" % _save.deepest_floor
	if _run_progress:
		_run_progress.max_value = float(_save.max_floor)
		_run_progress.value = float(_save.deepest_floor)
	if _stat_deaths:
		_stat_deaths.text = str(_save.deaths)
	if _stat_relics:
		_stat_relics.text = str(_save.relics)
	if _stat_run_time:
		_stat_run_time.text = _save.run_time
	if _stat_echoes:
		_stat_echoes.text = "%s" % _format_number(_save.echoes)


func _format_number(n: int) -> String:
	# Simple thousands-separator formatter
	var s := str(n)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return out


# ---------------------------------------------------------------------------
# Particle setup
# ---------------------------------------------------------------------------

func _setup_particles() -> void:
	# Ash particles
	var ash_mat := ParticleProcessMaterial.new()
	ash_mat.particle_flag_disable_z = true
	ash_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ash_mat.emission_box_extents = Vector3(640.0, 2.0, 0.0)
	ash_mat.direction = Vector3(0.0, 1.0, 0.0)
	ash_mat.spread = 25.0
	ash_mat.initial_velocity_min = 40.0
	ash_mat.initial_velocity_max = 80.0
	ash_mat.gravity = Vector3(0.0, 0.0, 0.0)
	ash_mat.scale_min = 1.0
	ash_mat.scale_max = 3.0
	ash_mat.color = Color(0.761, 0.757, 0.733, 0.55)
	_ash_particles.process_material = ash_mat

	# Ember particles
	var emb_mat := ParticleProcessMaterial.new()
	emb_mat.particle_flag_disable_z = true
	emb_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	emb_mat.emission_box_extents = Vector3(640.0, 2.0, 0.0)
	emb_mat.direction = Vector3(0.0, 1.0, 0.0)
	emb_mat.spread = 30.0
	emb_mat.initial_velocity_min = 35.0
	emb_mat.initial_velocity_max = 70.0
	emb_mat.gravity = Vector3(0.0, 0.0, 0.0)
	emb_mat.scale_min = 1.0
	emb_mat.scale_max = 2.5
	emb_mat.color = Colors.EMBER
	_ember_particles.process_material = emb_mat
	var emb_ci := CanvasItemMaterial.new()
	emb_ci.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_ember_particles.material = emb_ci


# ---------------------------------------------------------------------------
# Styling helpers
# ---------------------------------------------------------------------------

func _style_character_card() -> void:
	if not _character_card:
		return
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(Colors.BG_1.r, Colors.BG_1.g, Colors.BG_1.b, 0.85)
	card_style.border_width_left = 1
	card_style.border_width_right = 1
	card_style.border_width_top = 1
	card_style.border_width_bottom = 1
	card_style.border_color = Colors.RULE
	_character_card.add_theme_stylebox_override("panel", card_style)


func _style_progress_bar() -> void:
	if not _run_progress:
		return
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Colors.EMBER_DEEP
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("#0e1015")
	bg_sb.border_width_left = 1
	bg_sb.border_width_right = 1
	bg_sb.border_width_top = 1
	bg_sb.border_width_bottom = 1
	bg_sb.border_color = Colors.RULE
	_run_progress.add_theme_stylebox_override("fill", fill_sb)
	_run_progress.add_theme_stylebox_override("background", bg_sb)


func _apply_title_styles() -> void:
	var eyebrow: Label = %EyebrowLabel
	var title: Label   = %GameTitle

	if eyebrow:
		eyebrow.label_settings = _make_label_settings(_MONO_PATH, 10, Colors.INK_3, 4)
	if title:
		title.label_settings = _make_label_settings(_CINZEL_PATH, 92, Colors.INK_0, 11)

	var subtitle := get_node_or_null("UI/TitleBlock/Subtitle") as Label
	if subtitle:
		subtitle.label_settings = _make_label_settings(_CINZEL_PATH, 11, Colors.INK_2, 4)

	_style_card_labels()


func _style_card_labels() -> void:
	var vessel_label := get_node_or_null(
		"UI/CharacterCard/MarginContainer/VBoxContainer/CardHeader/VesselLabel") as Label
	if vessel_label:
		vessel_label.label_settings = _make_label_settings(_MONO_PATH, 9, Colors.INK_3, 3)

	if _active_tag:
		_active_tag.label_settings = _make_label_settings(_MONO_PATH, 9, Colors.EMBER, 3)

	if _char_name:
		_char_name.label_settings = _make_label_settings(_CINZEL_PATH, 22, Colors.INK_0, 2)

	if _char_sub:
		_char_sub.label_settings = _make_label_settings(_MONO_PATH, 10, Colors.INK_2, 2)

	var last_label := get_node_or_null(
		"UI/CharacterCard/MarginContainer/VBoxContainer/LastAscentLabel") as Label
	if last_label:
		last_label.label_settings = _make_label_settings(_MONO_PATH, 9, Colors.INK_3, 3)

	if _floor_label:
		_floor_label.label_settings = _make_label_settings(_CINZEL_PATH, 28, Colors.EMBER)

	var floor_max := get_node_or_null(
		"UI/CharacterCard/MarginContainer/VBoxContainer/FloorRow/FloorMax") as Label
	if floor_max:
		floor_max.label_settings = _make_label_settings(_MONO_PATH, 10, Colors.INK_2)

	_style_stat_grid()


func _style_stat_grid() -> void:
	var grid := get_node_or_null(
		"UI/CharacterCard/MarginContainer/VBoxContainer/StatsGrid") as GridContainer
	if not grid:
		return
	var key_names := ["StatDeathsKey", "StatRelicsKey", "StatRunTimeKey", "StatEchoesKey"]
	var val_names := ["StatDeaths", "StatRelics", "StatRunTime", "StatEchoes"]
	for kname in key_names:
		var n := grid.get_node_or_null(kname) as Label
		if n:
			n.label_settings = _make_label_settings(_MONO_PATH, 10, Colors.INK_3, 1)
	for vname in val_names:
		var n := grid.get_node_or_null(vname) as Label
		if n:
			n.label_settings = _make_label_settings(_MONO_PATH, 10, Colors.INK_1, 1)


func _make_label_settings(font_path: String, size: int, color: Color, spacing: int = 0) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	if ResourceLoader.exists(font_path):
		var fv := FontVariation.new()
		fv.base_font = load(font_path)
		fv.spacing_glyph = spacing
		ls.font = fv
	return ls
