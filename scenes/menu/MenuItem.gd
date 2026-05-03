extends Button
class_name MenuItem

# Self-contained menu item. Call setup() before adding to the scene tree.

var _label_text: String = ""
var _is_primary: bool = false

# Child node references — built in _ready()
var _indicator: Node2D
var _indicator_diamond: ColorRect
var _indicator_bar: ColorRect
var _item_label: Label
var _ascend_tag: Label
var _sparks: GPUParticles2D

# Tween handles
var _hover_tween: Tween
var _click_tween: Tween

# Base x position (before hover offset)
const _BASE_X := 0.0
const _HOVER_X := 8.0
const _PRESS_X := 10.0

const _CINZEL_PATH := "res://fonts/Cinzel-SemiBold.ttf"
const _MONO_PATH   := "res://fonts/JetBrainsMono-Regular.ttf"


func setup(label_text: String, is_primary: bool) -> void:
	_label_text = label_text
	_is_primary = is_primary


func _ready() -> void:
	# Clear any inherited button appearance
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())

	focus_mode = FOCUS_ALL
	custom_minimum_size = Vector2(380, 44)

	_build_selection_indicator()
	_build_label()
	_build_sparks()

	# Connect signals
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	mouse_entered.connect(_on_mouse_entered)


func _build_selection_indicator() -> void:
	_indicator = Node2D.new()
	_indicator.name = "SelectionIndicator"
	_indicator.modulate.a = 0.0
	add_child(_indicator)

	# 8×8 diamond (ColorRect rotated 45°)
	_indicator_diamond = ColorRect.new()
	_indicator_diamond.name = "Diamond"
	_indicator_diamond.color = Colors.EMBER
	_indicator_diamond.size = Vector2(8.0, 8.0)
	_indicator_diamond.pivot_offset = Vector2(4.0, 4.0)
	_indicator_diamond.rotation_degrees = 45.0
	_indicator_diamond.position = Vector2(-14.0, 18.0)
	_indicator.add_child(_indicator_diamond)

	# 16×1 bar
	_indicator_bar = ColorRect.new()
	_indicator_bar.name = "Bar"
	_indicator_bar.color = Colors.EMBER
	_indicator_bar.size = Vector2(16.0, 1.0)
	_indicator_bar.position = Vector2(-14.0, 22.0)
	_indicator.add_child(_indicator_bar)


func _build_label() -> void:
	# HBoxContainer fills the button from x=38 rightward, so label and tag lay out inline.
	var row := HBoxContainer.new()
	row.name = "LabelRow"
	row.anchor_left = 0.0
	row.anchor_top = 0.0
	row.anchor_right = 1.0
	row.anchor_bottom = 1.0
	row.offset_left = 38.0
	row.offset_top = 0.0
	row.offset_right = 0.0
	row.offset_bottom = 0.0
	add_child(row)

	_item_label = Label.new()
	_item_label.name = "ItemLabel"
	_item_label.text = _label_text
	_item_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_item_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_item_label.size_flags_vertical = Control.SIZE_FILL

	var ls := LabelSettings.new()
	ls.font_color = Colors.INK_1

	if _is_primary:
		ls.font_size = 30
		if ResourceLoader.exists(_CINZEL_PATH):
			var fv := FontVariation.new()
			fv.base_font = load(_CINZEL_PATH)
			fv.spacing_glyph = 7
			ls.font = fv
	else:
		ls.font_size = 22
		if ResourceLoader.exists(_CINZEL_PATH):
			var fv := FontVariation.new()
			fv.base_font = load(_CINZEL_PATH)
			fv.spacing_glyph = 5
			ls.font = fv

	_item_label.label_settings = ls
	row.add_child(_item_label)

	# AscendTag — inline after the label, only for primary item
	_ascend_tag = Label.new()
	_ascend_tag.name = "AscendTag"
	_ascend_tag.text = "▸ ASCEND"
	_ascend_tag.visible = _is_primary
	_ascend_tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ascend_tag.size_flags_vertical = Control.SIZE_FILL

	var atls := LabelSettings.new()
	atls.font_size = 10
	atls.font_color = Color(Colors.EMBER.r, Colors.EMBER.g, Colors.EMBER.b, 0.55)
	if ResourceLoader.exists(_MONO_PATH):
		var fv := FontVariation.new()
		fv.base_font = load(_MONO_PATH)
		atls.font = fv
	_ascend_tag.label_settings = atls
	row.add_child(_ascend_tag)


func _build_sparks() -> void:
	_sparks = GPUParticles2D.new()
	_sparks.name = "EmberSparks"
	_sparks.amount = 8
	_sparks.lifetime = 2.0
	_sparks.emitting = false
	_sparks.position = Vector2(200.0, 22.0)

	var mat := ParticleProcessMaterial.new()
	mat.particle_flag_disable_z = true
	mat.direction = Vector3(0.0, -1.0, 0.0)
	mat.spread = 40.0
	mat.initial_velocity_min = 20.0
	mat.initial_velocity_max = 50.0
	mat.gravity = Vector3(0.0, 0.0, 0.0)
	mat.scale_min = 1.0
	mat.scale_max = 2.0
	mat.color = Colors.EMBER
	_sparks.process_material = mat

	add_child(_sparks)


# ---------------------------------------------------------------------------
# Focus / interaction handlers
# ---------------------------------------------------------------------------

func _on_focus_entered() -> void:
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween().set_parallel(true)

	# Slide position.x to HOVER_X
	_hover_tween.tween_property(
		self, "position:x", _HOVER_X, 0.18
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).from(position.x)

	# Fade indicator in
	_hover_tween.tween_property(
		_indicator, "modulate:a", 1.0, 0.2
	).from(_indicator.modulate.a)

	# Font color to INK_0
	_item_label.label_settings.font_color = Colors.INK_0

	# AscendTag fully visible on hover
	if _is_primary and _ascend_tag:
		_ascend_tag.label_settings.font_color = Colors.EMBER

	# Sparks
	_sparks.emitting = true


func _on_focus_exited() -> void:
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween().set_parallel(true)

	# Return to base position
	_hover_tween.tween_property(
		self, "position:x", _BASE_X, 0.18
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).from(position.x)

	# Fade indicator out
	_hover_tween.tween_property(
		_indicator, "modulate:a", 0.0, 0.2
	).from(_indicator.modulate.a)

	# Font color back to INK_1
	_item_label.label_settings.font_color = Colors.INK_1

	# AscendTag dim on idle
	if _is_primary and _ascend_tag:
		_ascend_tag.label_settings.font_color = Color(Colors.EMBER.r, Colors.EMBER.g, Colors.EMBER.b, 0.55)

	# Stop sparks
	_sparks.emitting = false


func _on_button_down() -> void:
	if _click_tween:
		_click_tween.kill()
	_click_tween = create_tween().set_parallel(true)
	_click_tween.tween_property(self, "position:x", _PRESS_X, 0.08).from(position.x)
	_click_tween.tween_property(self, "scale", Vector2(1.0, 0.98), 0.08)


func _on_button_up() -> void:
	if _click_tween:
		_click_tween.kill()
	_click_tween = create_tween().set_parallel(true)
	_click_tween.tween_property(self, "position:x", _HOVER_X, 0.08).from(position.x)
	_click_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)


func _on_mouse_entered() -> void:
	grab_focus()
