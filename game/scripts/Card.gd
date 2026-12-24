extends Node2D
## 2.5D masquerade card: drop shadow from z_lift, velocity tilt, fake-3D flip.

signal hover_changed(card: Node2D, hovering: bool)
signal motion_finished
signal flip_midpoint

const CARD_W := 92.0
const CARD_H := 128.0
const HOVER_LIFT := 22.0
const HOVER_SCALE := 1.12

@onready var shadow: Sprite2D = $Shadow
@onready var lift: Node2D = $Lift
@onready var flip: Node2D = $Lift/Flip
@onready var back_sprite: Sprite2D = $Lift/Flip/Back
@onready var front_sprite: Sprite2D = $Lift/Flip/Front
@onready var plant_overlay: Sprite2D = $Lift/Flip/PlantOverlay
@onready var rim: Sprite2D = $Lift/Flip/Rim
@onready var rank_label: Label = $Lift/Flip/Front/Rank
@onready var suit_sprite: Sprite2D = $Lift/Flip/Front/Suit
@onready var area: Area2D = $Area2D

var rank: String = "A"
var suit: String = "S"
var face_up: bool = false
var is_plant_zero: bool = false
var hover_enabled: bool = false
var z_lift: float = 0.0
var rest_position := Vector2.ZERO
var rest_rotation: float = 0.0
var rest_scale := Vector2.ONE
var flying: bool = false

var _hovering := false
var _prev_pos := Vector2.ZERO
var _tilt: float = 0.0
var _flip_tween: Tween
var _motion_tween: Tween
var _rim_on := false
var _custom_face := false


func _ready() -> void:
	_apply_art()
	_refresh_face()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans", "Inter"])
	rank_label.add_theme_font_override("font", font)
	_prev_pos = global_position
	area.input_pickable = true
	area.mouse_entered.connect(_on_mouse_entered)
	area.mouse_exited.connect(_on_mouse_exited)
	set_process(true)


func setup(p_rank: String, p_suit: String, p_face_up: bool, plant_zero: bool = false) -> void:
	rank = p_rank
	suit = p_suit
	face_up = p_face_up
	is_plant_zero = plant_zero
	if is_node_ready():
		_apply_art()
		_refresh_face()


func _apply_art() -> void:
	back_sprite.texture = TableArt.load_or_make("res://assets/cards/card_back.png", TableArt.make_card_back)
	front_sprite.texture = TableArt.load_or_make("res://assets/cards/card_front.png", TableArt.make_card_front)
	plant_overlay.texture = TableArt.load_or_make("res://assets/cards/plant_zero_overlay.png", TableArt.make_plant_overlay)
	shadow.texture = TableArt.make_shadow()
	rim.texture = TableArt.radial_glow(120, 156, Color(0.45, 0.92, 1.0, 0.85), 0.35)
	var face_path := "res://assets/cards/card_%s%s.png" % [rank, suit]
	_custom_face = ResourceLoader.exists(face_path) and not is_plant_zero
	if _custom_face:
		front_sprite.texture = load(face_path)
	_paint_rank_suit()
	_refresh_face()


func _paint_rank_suit() -> void:
	if is_plant_zero:
		return
	var red := suit == "H" or suit == "D"
	var ink := Color(0.62, 0.12, 0.14, 1) if red else Color(0.10, 0.09, 0.10, 1)
	rank_label.text = rank
	rank_label.add_theme_color_override("font_color", ink)
	suit_sprite.texture = TableArt.make_suit_pip(suit, ink)
	suit_sprite.modulate = Color.WHITE


func _refresh_face() -> void:
	var show_front := face_up
	back_sprite.visible = not show_front
	front_sprite.visible = show_front and not is_plant_zero
	plant_overlay.visible = show_front and is_plant_zero
	var draw_pips := show_front and not is_plant_zero and not _custom_face
	rank_label.visible = draw_pips
	suit_sprite.visible = draw_pips
	if show_front and is_plant_zero:
		front_sprite.visible = false


func set_face_up(up: bool) -> void:
	face_up = up
	_refresh_face()


func set_rim(on: bool) -> void:
	_rim_on = on
	rim.visible = on


func _process(delta: float) -> void:
	var vel := (global_position - _prev_pos) / maxf(delta, 0.0001)
	_prev_pos = global_position
	var target_tilt := clampf(vel.x * 0.012, -0.28, 0.28)
	if _hovering:
		var mouse := get_global_mouse_position()
		target_tilt += clampf((mouse.x - global_position.x) * 0.004, -0.18, 0.18)
	_tilt = lerpf(_tilt, target_tilt, 1.0 - exp(-delta * 14.0))
	if not flying:
		rotation = rest_rotation + _tilt
	_update_shadow()
	_update_hover_pose(delta)


func _update_shadow() -> void:
	var lift_k := clampf(z_lift / 48.0, 0.0, 1.0)
	shadow.position = Vector2(6.0 + 10.0 * lift_k, 10.0 + 16.0 * lift_k)
	shadow.scale = Vector2(1.05 + 0.35 * lift_k, 0.55 + 0.25 * lift_k)
	shadow.modulate = Color(1, 1, 1, 0.55 - 0.28 * lift_k)
	lift.position = Vector2(0.0, -z_lift)


func _update_hover_pose(delta: float) -> void:
	if flying:
		return
	var want_lift := HOVER_LIFT if _hovering else 0.0
	var want_scale := HOVER_SCALE if _hovering else 1.0
	z_lift = lerpf(z_lift, want_lift, 1.0 - exp(-delta * 16.0))
	var s := lerpf(scale.x, rest_scale.x * want_scale, 1.0 - exp(-delta * 16.0))
	scale = Vector2(s, s)
	z_index = 30 if _hovering else int(rest_position.x) % 10


func set_rest(pos: Vector2, rot: float, scl: Vector2 = Vector2.ONE) -> void:
	rest_position = pos
	rest_rotation = rot
	rest_scale = scl


func snap_to_rest() -> void:
	flying = false
	position = rest_position
	rotation = rest_rotation
	scale = rest_scale
	z_lift = 0.0


func fly_bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, duration: float, spin: float, on_done: Callable = Callable()) -> Tween:
	flying = true
	hover_enabled = false
	_hovering = false
	if _motion_tween and _motion_tween.is_valid():
		_motion_tween.kill()
	position = p0
	scale = Vector2(0.72, 0.72)
	z_lift = 36.0
	_motion_tween = create_tween()
	_motion_tween.tween_method(func(t: float) -> void:
		var u := 1.0 - t
		position = u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3
		rotation = spin * t
		z_lift = 36.0 * (1.0 - t) + 8.0 * t
		# 0.72 -> 1.08 -> 1.0
		var pop := 0.72
		if t < 0.7:
			pop = lerpf(0.72, 1.08, t / 0.7)
		else:
			pop = lerpf(1.08, 1.0, (t - 0.7) / 0.3)
		scale = Vector2(pop, pop)
	, 0.0, 1.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_motion_tween.tween_callback(func() -> void:
		_land_squash()
		motion_finished.emit()
		if on_done.is_valid():
			on_done.call()
	)
	return _motion_tween


func _land_squash() -> void:
	flying = false
	z_lift = 0.0
	position = rest_position if rest_position != Vector2.ZERO else position
	rotation = rest_rotation
	var tw := create_tween()
	scale = Vector2(1.10, 0.88)
	tw.tween_property(self, "scale", rest_scale, 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func flip_anticipated(to_face_up: bool, on_mid: Callable = Callable()) -> Tween:
	if _flip_tween and _flip_tween.is_valid():
		_flip_tween.kill()
	flying = true
	_flip_tween = create_tween()
	# ~180 ms lift-and-hold anticipation
	_flip_tween.tween_property(self, "z_lift", 28.0, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_flip_tween.tween_interval(0.08)
	_flip_tween.tween_property(flip, "scale:x", 0.0, 0.11).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_flip_tween.tween_callback(func() -> void:
		face_up = to_face_up
		_refresh_face()
		flip_midpoint.emit()
		if on_mid.is_valid():
			on_mid.call()
	)
	_flip_tween.tween_property(flip, "scale:x", 1.0, 0.11).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_flip_tween.tween_property(self, "z_lift", 0.0, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_flip_tween.tween_callback(func() -> void:
		flying = false
		flip.scale.x = 1.0
		motion_finished.emit()
	)
	return _flip_tween


func _on_mouse_entered() -> void:
	if not hover_enabled or flying:
		return
	_hovering = true
	hover_changed.emit(self, true)


func _on_mouse_exited() -> void:
	_hovering = false
	hover_changed.emit(self, false)


func hand_total_value() -> int:
	if is_plant_zero:
		return 0
	if rank == "A":
		return 11
	if rank == "J" or rank == "Q" or rank == "K" or rank == "10":
		return 10
	return int(rank)
