extends Button
class_name MenuItem

# Self-contained menu item. Call setup() before adding to the scene tree.

var _label_text: String = ""
var _is_primary: bool = false

var _indicator: Node2D
var _indicator_diamond: ColorRect
var _indicator_bar: ColorRect
var _item_label: Label
var _ascend_tag: Label
var _sparks: CPUParticles2D

var _hover_tween: Tween
var _click_tween: Tween

const _BASE_X  := 0.0
const _HOVER_X := 8.0
const _PRESS_X := 10.0

# Left margin reserved for the selection indicator.
const _IND_W   := 38.0
# Fixed width allocated for the "▸ ASCEND" tag on the primary item.
const _TAG_W   := 90.0

const _CINZEL_PATH := "res://fonts/Cinzel-SemiBold.ttf"
const _MONO_PATH   := "res://fonts/JetBrainsMono-Regular.ttf"


func setup(label_text: String, is_primary: bool) -> void:
	_label_text = label_text
	_is_primary = is_primary


func _ready() -> void:
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())

	focus_mode = FOCUS_ALL
	custom_minimum_size = Vector2(380, 52 if _is_primary else 44)

	_build_selection_indicator()
	_build_label()
	_build_sparks()

	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	mouse_entered.connect(_on_mouse_entered)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_label_layout()


func _update_label_layout() -> void:
	# size is (0,0) during _ready() — fall back to custom_minimum_size so the
	# labels are visible immediately; NOTIFICATION_RESIZED corrects to final size.
	var w := size.x if size.x > 0.0 else custom_minimum_size.x
	var h := size.y if size.y > 0.0 else custom_minimum_size.y
	if _item_label:
		var label_w := w - _IND_W - (_TAG_W if _is_primary else 0.0)
		_item_label.position = Vector2(_IND_W, 0.0)
		_item_label.size = Vector2(maxf(label_w, 0.0), h)
	if _ascend_tag and _is_primary:
		_ascend_tag.position = Vector2(w - _TAG_W, 0.0)
		_ascend_tag.size = Vector2(_TAG_W, h)


func _build_selection_indicator() -> void:
	_indicator = Node2D.new()
	_indicator.name = "SelectionIndicator"
	_indicator.modulate.a = 0.0
	add_child(_indicator)

	# 8×8 diamond within the 0–38 px left margin, vertically centred for a 44 px item.
	_indicator_diamond = ColorRect.new()
	_indicator_diamond.name = "Diamond"
	_indicator_diamond.color = Colors.EMBER
	_indicator_diamond.size = Vector2(8.0, 8.0)
	_indicator_diamond.pivot_offset = Vector2(4.0, 4.0)
	_indicator_diamond.rotation_degrees = 45.0
	_indicator_diamond.position = Vector2(6.0, 18.0)
	_indicator.add_child(_indicator_diamond)

	# 16×1 bar, 4 px gap from the diamond's right tip.
	_indicator_bar = ColorRect.new()
	_indicator_bar.name = "Bar"
	_indicator_bar.color = Colors.EMBER
	_indicator_bar.size = Vector2(16.0, 1.0)
	_indicator_bar.position = Vector2(20.0, 21.5)
	_indicator.add_child(_indicator_bar)


func _build_label() -> void:
	# Labels are direct children of the Button with explicit position/size,
	# updated by _update_label_layout() via NOTIFICATION_RESIZED.
	_item_label = Label.new()
	_item_label.name = "ItemLabel"
	_item_label.text = _label_text
	_item_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_item_label.label_settings = _make_item_label_settings()
	add_child(_item_label)

	_ascend_tag = Label.new()
	_ascend_tag.name = "AscendTag"
	_ascend_tag.text = "▸ ASCEND"
	_ascend_tag.visible = _is_primary
	_ascend_tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ascend_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_ascend_tag.label_settings = _make_tag_label_settings(0.55)
	add_child(_ascend_tag)

	_update_label_layout()


func _make_item_label_settings() -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font_color = Colors.INK_1
	ls.font_size = 30 if _is_primary else 22
	if ResourceLoader.exists(_CINZEL_PATH):
		var fv := FontVariation.new()
		fv.base_font = load(_CINZEL_PATH)
		fv.spacing_glyph = 7 if _is_primary else 5
		ls.font = fv
	return ls


func _make_tag_label_settings(alpha: float) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font_size = 10
	ls.font_color = Color(Colors.EMBER.r, Colors.EMBER.g, Colors.EMBER.b, alpha)
	if ResourceLoader.exists(_MONO_PATH):
		var fv := FontVariation.new()
		fv.base_font = load(_MONO_PATH)
		ls.font = fv
	return ls


func _build_sparks() -> void:
	_sparks = CPUParticles2D.new()
	_sparks.name = "EmberSparks"
	_sparks.amount = 8
	_sparks.lifetime = 2.0
	_sparks.lifetime_randomness = 0.4  # 1.2–2.0 s per particle (matches design stagger)
	_sparks.emitting = false
	# Rectangle spanning from selection indicator across label — matches design's per-item distribution
	_sparks.emission_shape        = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_sparks.emission_rect_extents = Vector2(80.0, 1.0)
	_sparks.position              = Vector2(_IND_W + 80.0, 22.0)
	_sparks.direction             = Vector2(0.0, -1.0)
	_sparks.spread                = 10.0   # mostly vertical, ±10° gives ±3–5 px lateral drift
	_sparks.initial_velocity_min  = 12.0
	_sparks.initial_velocity_max  = 24.0   # rise ≈ 14–48 px over lifetime → avg ~30 px
	_sparks.gravity               = Vector2.ZERO
	_sparks.scale_amount_min      = 0.25   # 8 px tex × 0.25 = 2 px (design: 2×2 px each)
	_sparks.scale_amount_max      = 0.40
	_sparks.color                 = Colors.EMBER
	# Fade: hold full opacity to mid-life, then fade to transparent
	var spark_fade := Gradient.new()
	spark_fade.colors  = PackedColorArray([Color(1,1,1,1), Color(1,1,1,0.9), Color(1,1,1,0)])
	spark_fade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	_sparks.color_ramp = spark_fade
	_sparks.texture = _make_soft_circle_texture(8)
	add_child(_sparks)


# ---------------------------------------------------------------------------
# Focus / interaction handlers
# ---------------------------------------------------------------------------

func _on_focus_entered() -> void:
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween().set_parallel(true)
	_hover_tween.tween_property(self, "position:x", _HOVER_X, 0.18) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).from(position.x)
	_hover_tween.tween_property(_indicator, "modulate:a", 1.0, 0.20).from(_indicator.modulate.a)

	_item_label.label_settings.font_color = Colors.INK_0
	if _is_primary and _ascend_tag:
		_ascend_tag.label_settings.font_color = Colors.EMBER

	_sparks.emitting = true


func _on_focus_exited() -> void:
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween().set_parallel(true)
	_hover_tween.tween_property(self, "position:x", _BASE_X, 0.18) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).from(position.x)
	_hover_tween.tween_property(_indicator, "modulate:a", 0.0, 0.20).from(_indicator.modulate.a)

	_item_label.label_settings.font_color = Colors.INK_1
	if _is_primary and _ascend_tag:
		_ascend_tag.label_settings = _make_tag_label_settings(0.55)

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


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

static func _make_soft_circle_texture(diameter: int) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors  = PackedColorArray([Color.WHITE, Color(1.0, 1.0, 1.0, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient  = grad
	tex.width     = diameter
	tex.height    = diameter
	tex.fill      = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to   = Vector2(1.0, 0.5)
	return tex
