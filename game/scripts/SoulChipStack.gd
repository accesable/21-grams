extends Node2D
## Cyan Soul Chip stack. Glow lives on a child so the lighting layer can pulse it.

@export var grams: int = 21
@export var chip_count: int = 5

@onready var glow: Sprite2D = $Glow
@onready var label: Label = $Grams

var _chips: Array[Sprite2D] = []
var _pulse_tween: Tween


func _ready() -> void:
	_rebuild()
	label.text = "%dg" % grams
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans", "Inter"])
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.75, 0.96, 1.0, 1))
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08, 1))
	label.add_theme_constant_override("outline_size", 4)


func _rebuild() -> void:
	for c in _chips:
		c.queue_free()
	_chips.clear()
	var tex: Texture2D = TableArt.load_or_make("res://assets/environment/soul_chip.png", TableArt.make_soul_chip)
	var glow_tex: Texture2D = TableArt.radial_glow(90, 90, Color(0.45, 0.92, 1.0, 0.7), 0.15)
	glow.texture = glow_tex
	glow.modulate = Color(0.55, 0.95, 1.0, 0.85)
	var n := clampi(chip_count, 1, 8)
	for i in n:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.position = Vector2(0, -float(i) * 7.0)
		spr.z_index = i
		add_child(spr)
		_chips.append(spr)
	label.position = Vector2(-28, 22)
	label.size = Vector2(56, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glow.position = Vector2(0, -float(n) * 3.0)


func pulse() -> void:
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = create_tween()
	glow.scale = Vector2(1.35, 1.35)
	glow.modulate.a = 1.0
	_pulse_tween.tween_property(glow, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pulse_tween.parallel().tween_property(glow, "modulate:a", 0.85, 0.28)
	var slam := create_tween()
	position.y += 0.0
	var rest := position
	slam.tween_property(self, "position:y", rest.y + 8.0, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	slam.tween_property(self, "position:y", rest.y, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
