class_name DebugHUD
extends CanvasLayer

## Built-in-font HUD. Debug mode is presentation-only and owns no gameplay time.

var _title_label: Label
var _countdown_label: Label
var _echo_count_label: Label
var _controls_label: Label
var _announcement_label: Label
var _debug_label: Label
var _debug_panel: ColorRect
var _announcement_remaining: float = 0.0


func _ready() -> void:
	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	_title_label = _make_label(root, Vector2(24.0, 20.0), Vector2(390.0, 42.0), 22)
	_title_label.text = "ME, AGAIN! — ECHO LAB"

	_countdown_label = _make_label(root, Vector2(470.0, 18.0), Vector2(340.0, 52.0), 28)
	_countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_echo_count_label = _make_label(root, Vector2(920.0, 22.0), Vector2(330.0, 42.0), 22)
	_echo_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_controls_label = _make_label(root, Vector2(20.0, 670.0), Vector2(1240.0, 34.0), 17)
	_controls_label.text = "MOVE  WASD / ARROWS     INK STRIKE  SPACE / ENTER     RESET  R     DEBUG  F1"
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_announcement_label = _make_label(root, Vector2(410.0, 290.0), Vector2(460.0, 100.0), 48)
	_announcement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_announcement_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_announcement_label.add_theme_color_override(&"font_color", Color(0.1, 0.38, 0.62, 1.0))
	_announcement_label.visible = false

	_debug_panel = ColorRect.new()
	_debug_panel.position = Vector2(20.0, 86.0)
	_debug_panel.size = Vector2(430.0, 252.0)
	_debug_panel.color = Color(0.06, 0.055, 0.05, 0.82)
	_debug_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_debug_panel)

	_debug_label = _make_label(root, Vector2(34.0, 98.0), Vector2(402.0, 226.0), 15)
	_debug_label.add_theme_color_override(&"font_color", Color(0.83, 0.93, 1.0, 1.0))
	_debug_label.add_theme_constant_override(&"outline_size", 0)
	set_debug_visible(false)
	reset_display()


func _process(delta: float) -> void:
	if _announcement_remaining <= 0.0:
		return
	_announcement_remaining = maxf(0.0, _announcement_remaining - delta)
	var ratio: float = _announcement_remaining / 1.0
	var pulse: float = 1.0 + sin(ratio * PI * 3.0) * 0.06
	_announcement_label.scale = Vector2(pulse, pulse)
	if _announcement_remaining <= 0.0:
		_announcement_label.visible = false
		_announcement_label.scale = Vector2.ONE


func update_snapshot(
		time_until_echo: float,
		active_echoes: int,
		segment_index: int,
		sample_count: int,
		player_state: StringName,
		hitbox_active: bool,
		playback_lines: Array[String]
) -> void:
	_countdown_label.text = "NEXT ECHO  %.2f s" % time_until_echo
	_echo_count_label.text = "ACTIVE ECHOES  %d/%d" % [
		active_echoes, GameplayConstants.MAX_ACTIVE_ECHOES
	]
	var debug_lines: Array[String] = [
		"DEBUG - F1",
		"Segment: %d" % segment_index,
		"Samples: %d / ~%d" % [sample_count, GameplayConstants.EXPECTED_SAMPLES_PER_SEGMENT],
		"Player state: %s" % String(player_state),
		"Live hitbox: %s" % ("ACTIVE" if hitbox_active else "inactive"),
		"Current path: cyan line / sample dots",
	]
	debug_lines.append_array(playback_lines)
	_debug_label.text = "\n".join(PackedStringArray(debug_lines))


func show_echo_announcement(generation_number: int) -> void:
	_announcement_label.text = "INK!  ECHO %d" % generation_number
	_announcement_label.visible = true
	_announcement_label.scale = Vector2.ONE
	_announcement_remaining = 1.0


func set_debug_visible(value: bool) -> void:
	_debug_panel.visible = value
	_debug_label.visible = value


func reset_display() -> void:
	_countdown_label.text = "NEXT ECHO  %.2f s" % GameplayConstants.ECHO_SEGMENT_DURATION
	_echo_count_label.text = "ACTIVE ECHOES  0/%d" % GameplayConstants.MAX_ACTIVE_ECHOES
	_announcement_remaining = 0.0
	_announcement_label.visible = false
	_announcement_label.scale = Vector2.ONE


func _make_label(
		parent: Control,
		label_position: Vector2,
		label_size: Vector2,
		font_size: int
) -> Label:
	var label: Label = Label.new()
	label.position = label_position
	label.size = label_size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", Color(0.08, 0.075, 0.07, 1.0))
	label.add_theme_color_override(&"font_outline_color", Color(0.97, 0.95, 0.9, 0.95))
	label.add_theme_constant_override(&"outline_size", 4)
	parent.add_child(label)
	return label
