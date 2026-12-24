extends Node2D
## Table sandbox: parlor, three CharacterPuppet seats, Soul Chips, and card-motion beats.

const HIT_STOP_EPSILON := 0.0001
const DEAL_STAGGER := 0.085
const RANKS := ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]
const SUITS := ["S", "H", "D", "C"]

@onready var camera: Camera2D = $Camera2D
@onready var backdrop: Sprite2D = $World/Backdrop
@onready var curtain_left: Sprite2D = $World/CurtainLeft
@onready var curtain_right: Sprite2D = $World/CurtainRight
@onready var candle_left: Sprite2D = $World/CandleLeft
@onready var candle_right: Sprite2D = $World/CandleRight
@onready var glow_left: Sprite2D = $World/LightingLayer/CandleGlowLeft
@onready var glow_right: Sprite2D = $World/LightingLayer/CandleGlowRight
@onready var plant_pulse: Sprite2D = $World/LightingLayer/PlantPulse
@onready var coward: Node2D = $World/Seats/CowardSeat
@onready var dealer: Node2D = $World/Seats/DealerSeat
@onready var maniac: Node2D = $World/Seats/ManiacSeat
@onready var table_sprite: Sprite2D = $World/TableSprite
@onready var shoe_sprite: Sprite2D = $World/ShoeSprite
@onready var coward_hand: Node2D = $World/Hands/CowardHand
@onready var player_hand: Node2D = $World/Hands/PlayerHand
@onready var maniac_hand: Node2D = $World/Hands/ManiacHand
@onready var dealer_hand: Node2D = $World/Hands/DealerHand
@onready var flight: Node2D = $World/FlightLayer
@onready var coward_chips: Node2D = $World/Chips/CowardChips
@onready var player_chips: Node2D = $World/Chips/PlayerChips
@onready var maniac_chips: Node2D = $World/Chips/ManiacChips
@onready var dealer_chips: Node2D = $World/Chips/DealerChips
@onready var vignette: Sprite2D = $World/Vignette
@onready var comic: Label = $World/ComicFlash
@onready var beat_label: Label = %BeatLabel

var card_scene: PackedScene = preload("res://scenes/Card.tscn")

var _deck: Array[Dictionary] = []
var _dealt := false
var _busy := false
var _queue: Array[String] = []
var _shoe_rest := Vector2.ZERO
var _plant_card: Node2D
var _peek_card: Node2D
var _force_seat_i := 0

var _cam_zoom_tween: Tween
var _shake_time := 0.0
var _shake_duration := 0.0
var _shake_amplitude := 0.0
var _shake_seed := 0.0
var _last_ticks_msec: int = 0
var _hit_stop_until_msec: int = 0
var _hit_stop_active := false
var _prev_time_scale := 1.0
var _flicker_t := 0.0
var _comic_tween: Tween

var _capture_dir := ""
var _walkthrough := false


func _ready() -> void:
	_apply_vietnamese_font()
	_dress_table()
	_shoe_rest = shoe_sprite.position
	_shuffle_deck()
	dealer.hit_stop_requested.connect(_on_hit_stop_requested)
	dealer.camera_punch_requested.connect(_on_camera_punch_requested)
	dealer.screen_shake_requested.connect(_on_screen_shake_requested)
	dealer.set_stage(0, false)
	_last_ticks_msec = Time.get_ticks_msec()
	_set_beat("idle")
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_viewport().physics_object_picking = true
	get_viewport().gui_release_focus()
	_parse_cli()
	if _walkthrough or _capture_dir != "":
		call_deferred("_run_walkthrough")


func _parse_cli() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--walkthrough":
			_walkthrough = true
		elif arg.begins_with("--capture-dir="):
			_capture_dir = arg.substr("--capture-dir=".length())
			_walkthrough = true


func _apply_vietnamese_font() -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans", "Noto Serif", "Inter"])
	comic.add_theme_font_override("font", font)
	beat_label.add_theme_font_override("font", font)


func _dress_table() -> void:
	backdrop.texture = TableArt.load_or_make("res://assets/environment/parlor_backdrop.png", TableArt.make_backdrop)
	curtain_left.texture = TableArt.load_or_make("res://assets/environment/curtain_left.png", func() -> Texture2D: return TableArt.make_curtain(true))
	curtain_right.texture = TableArt.load_or_make("res://assets/environment/curtain_right.png", func() -> Texture2D: return TableArt.make_curtain(false))
	var candle_tex: Texture2D = TableArt.load_or_make("res://assets/environment/candelabra.png", TableArt.make_candelabra)
	candle_left.texture = candle_tex
	candle_right.texture = candle_tex
	table_sprite.texture = TableArt.load_or_make("res://assets/environment/table.png", TableArt.make_table)
	shoe_sprite.texture = TableArt.load_or_make("res://assets/environment/shoe.png", TableArt.make_shoe)
	vignette.texture = TableArt.load_or_make("res://assets/environment/vignette.png", TableArt.make_vignette)
	var amber := TableArt.radial_glow(220, 220, Color(1.0, 0.70, 0.28, 0.55), 0.05)
	glow_left.texture = amber
	glow_right.texture = amber
	_set_additive(glow_left)
	_set_additive(glow_right)
	plant_pulse.texture = TableArt.radial_glow(180, 180, Color(0.45, 0.92, 1.0, 0.8), 0.1)
	_set_additive(plant_pulse)


func _set_additive(item: CanvasItem) -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	item.material = mat


func _unhandled_input(event: InputEvent) -> void:
	if _walkthrough:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key := event as InputEventKey
	var beat := ""
	match key.keycode:
		KEY_D:
			beat = "deal"
		KEY_H:
			beat = "hit"
		KEY_X:
			beat = "showdown"
		KEY_P:
			beat = "peek"
		KEY_0, KEY_KP_0:
			beat = "plant"
		KEY_F:
			beat = "force"
		KEY_S:
			beat = "swap"
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			beat = "slam"
		KEY_R:
			beat = "reset"
		KEY_1, KEY_KP_1:
			dealer.set_stage(0)
			get_viewport().set_input_as_handled()
			return
		KEY_2, KEY_KP_2:
			dealer.set_stage(1)
			get_viewport().set_input_as_handled()
			return
		KEY_3, KEY_KP_3:
			dealer.set_stage(2)
			get_viewport().set_input_as_handled()
			return
		KEY_4, KEY_KP_4:
			dealer.set_stage(3)
			get_viewport().set_input_as_handled()
			return
		_:
			return
	_enqueue(beat)
	get_viewport().set_input_as_handled()


func _enqueue(beat: String) -> void:
	if beat == "reset":
		_queue.clear()
		_busy = false
		_reset_table()
		return
	_queue.append(beat)
	_pump()


func _pump() -> void:
	if _busy or _queue.is_empty():
		return
	_busy = true
	var beat: String = _queue.pop_front()
	_set_beat(beat)
	match beat:
		"deal":
			await _beat_deal()
		"hit":
			await _beat_hit()
		"showdown":
			await _beat_showdown()
		"peek":
			await _beat_peek()
		"plant":
			await _beat_plant()
		"force":
			await _beat_force()
		"swap":
			await _beat_swap()
		"slam":
			await _beat_slam()
		_:
			pass
	_busy = false
	if _queue.is_empty():
		_set_beat("idle")
	_pump()


func _process(delta: float) -> void:
	var now := Time.get_ticks_msec()
	var wall_dt := float(now - _last_ticks_msec) / 1000.0
	_last_ticks_msec = now
	_update_shake(wall_dt)
	_update_hit_stop(now)
	_flicker_t += wall_dt
	var flick := 0.82 + 0.18 * sin(_flicker_t * 11.0) + 0.06 * sin(_flicker_t * 23.0)
	glow_left.modulate.a = flick
	glow_right.modulate.a = 0.78 + 0.22 * sin(_flicker_t * 9.4 + 1.2)


func _exit_tree() -> void:
	if _hit_stop_active:
		Engine.time_scale = _prev_time_scale
		_hit_stop_active = false


func _set_beat(beat: String) -> void:
	beat_label.text = "Beat · %s" % beat


# ---------------------------------------------------------------- deck / cards

func _shuffle_deck() -> void:
	_deck.clear()
	for s in SUITS:
		for r in RANKS:
			_deck.append({"rank": r, "suit": s})
	_deck.shuffle()


func _draw_spec() -> Dictionary:
	if _deck.is_empty():
		_shuffle_deck()
	return _deck.pop_back()


func _spawn_card(spec: Dictionary, face_up: bool, plant_zero: bool = false) -> Node2D:
	var card: Node2D = card_scene.instantiate()
	flight.add_child(card)
	card.setup(String(spec.get("rank", "A")), String(spec.get("suit", "S")), face_up, plant_zero)
	card.global_position = shoe_sprite.global_position
	return card


func _shoe_recoil() -> void:
	var tw := create_tween()
	shoe_sprite.position = _shoe_rest + Vector2(-6, 3)
	shoe_sprite.scale = Vector2(1.08, 0.90)
	tw.tween_property(shoe_sprite, "position", _shoe_rest, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(shoe_sprite, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _deal_to(hand: Node2D, face_up: bool) -> void:
	var spec := _draw_spec()
	var card := _spawn_card(spec, face_up)
	var start := shoe_sprite.global_position
	var dest := hand.global_position
	var mid_a := start.lerp(dest, 0.35) + Vector2(0, -90)
	var mid_b := start.lerp(dest, 0.75) + Vector2(0, -40)
	var tw: Tween = card.fly_bezier(start, mid_a, mid_b, dest, 0.34, randf_range(-0.8, 0.8))
	_shoe_recoil()
	if tw:
		await tw.finished
	hand.add_card(card)
	card.snap_to_rest()


# ---------------------------------------------------------------- beats

func _beat_deal() -> void:
	if _dealt:
		return
	var order: Array[Node2D] = [coward_hand, player_hand, maniac_hand, dealer_hand]
	for round_i in 2:
		for seat_i in order.size():
			var hand: Node2D = order[seat_i]
			var face := hand == player_hand
			if hand == dealer_hand and round_i == 0:
				face = true  # House shows its first card
			await _deal_to(hand, face)
			await get_tree().create_timer(DEAL_STAGGER).timeout
	_dealt = true


func _beat_hit() -> void:
	if not _dealt:
		await _beat_deal()
	await _deal_to(player_hand, true)


func _beat_showdown() -> void:
	if not _dealt:
		await _beat_deal()
	await _flash_comic("XÉT!")
	var seats: Array[Node2D] = [coward_hand, maniac_hand, dealer_hand]
	for hand in seats:
		await get_tree().create_timer(0.45).timeout  # heartbeat pause
		for card in hand.cards:
			if card.face_up:
				continue
			var tw: Tween = card.flip_anticipated(true)
			if tw:
				await tw.finished
			_hit_stop(0.05)
			_on_camera_punch_requested(1.05, 0.08, 0.06, 0.16)
			await get_tree().create_timer(0.12).timeout
		if hand.is_quac():
			await _flash_comic("QUẮC!")
		elif hand.is_twenty_one():
			await _flash_comic("21!")
	if player_hand.is_quac():
		await _flash_comic("QUẮC!")
	elif player_hand.is_twenty_one():
		await _flash_comic("21!")


func _beat_peek() -> void:
	if _peek_card and is_instance_valid(_peek_card):
		_peek_card.queue_free()
	var spec := _draw_spec()
	_deck.append(spec)  # peek does not consume the shoe
	_peek_card = _spawn_card(spec, false)
	_peek_card.flying = true
	_peek_card.z_index = 45
	_peek_card.z_lift = 34.0
	_on_camera_punch_requested(1.06, 0.12, 0.7, 0.18)
	camera.offset = Vector2(40, 28)
	var tw := create_tween()
	tw.tween_property(_peek_card, "global_position", shoe_sprite.global_position + Vector2(-78, -86), 0.16)
	tw.parallel().tween_property(_peek_card, "rotation", -0.22, 0.16)
	tw.parallel().tween_property(_peek_card, "scale", Vector2(1.12, 1.12), 0.16)
	tw.tween_callback(func() -> void:
		_peek_card.set_rim(true)
		_peek_card.flip_anticipated(true)
	)
	await get_tree().create_timer(0.90).timeout
	_peek_card.set_rim(false)
	_peek_card.set_face_up(false)
	var back := create_tween()
	back.tween_property(_peek_card, "global_position", shoe_sprite.global_position, 0.12)
	back.parallel().tween_property(_peek_card, "rotation", 0.0, 0.12)
	await back.finished
	_peek_card.queue_free()
	_peek_card = null
	camera.offset = Vector2.ZERO


func _beat_plant() -> void:
	if _plant_card and is_instance_valid(_plant_card):
		_plant_card.queue_free()
	_plant_card = _spawn_card({"rank": "0", "suit": "S"}, true, true)
	_plant_card.global_position = shoe_sprite.global_position + Vector2(0, -220)
	_plant_card.z_lift = 40.0
	plant_pulse.visible = true
	plant_pulse.modulate.a = 0.0
	plant_pulse.scale = Vector2(0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(_plant_card, "global_position", shoe_sprite.global_position + Vector2(0, -18), 0.28) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(plant_pulse, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(plant_pulse, "scale", Vector2.ONE, 0.22)
	await tw.finished
	_plant_card.z_lift = 0.0
	_shoe_recoil()
	var fade := create_tween()
	fade.tween_property(plant_pulse, "modulate:a", 0.0, 0.35)
	await fade.finished
	plant_pulse.visible = false


func _beat_force() -> void:
	if not _dealt:
		await _beat_deal()
	var seats: Array[Node2D] = [player_hand, coward_hand, maniac_hand]
	var hand: Node2D = seats[_force_seat_i % seats.size()]
	_force_seat_i += 1
	var spec := _draw_spec()
	var card := _spawn_card(spec, hand == player_hand)
	card.flying = true
	var dest: Vector2 = hand.global_position
	var tw := create_tween()
	tw.tween_property(card, "global_position", dest, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_hit_stop(0.05)
	_on_screen_shake_requested(4.0, 0.16)
	hand.add_card(card)
	card.snap_to_rest()
	_shoe_recoil()


func _beat_swap() -> void:
	if not _dealt:
		await _beat_deal()
	var a: Node2D = player_hand.top_card()
	var b: Node2D = coward_hand.top_card()
	if a == null or b == null:
		return
	player_hand.remove_card(a)
	coward_hand.remove_card(b)
	var a_from: Vector2 = a.global_position
	var b_from: Vector2 = b.global_position
	a.reparent(flight)
	b.reparent(flight)
	a.global_position = a_from
	b.global_position = b_from
	a.flying = true
	b.flying = true
	a.z_index = 42
	b.z_index = 41
	a.z_lift = 30.0
	b.z_lift = 18.0
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var a_mid := a_from.lerp(b_from, 0.5) + Vector2(0, -70)
		var b_mid := b_from.lerp(a_from, 0.5) + Vector2(0, 50)
		a.global_position = _quad(a_from, a_mid, b_from, t)
		b.global_position = _quad(b_from, b_mid, a_from, t)
	, 0.0, 1.0, 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(0.19).timeout
	plant_pulse.visible = true
	plant_pulse.global_position = a_from.lerp(b_from, 0.5)
	plant_pulse.modulate.a = 1.0
	await tw.finished
	coward_hand.add_card(a)
	player_hand.add_card(b)
	a.snap_to_rest()
	b.snap_to_rest()
	var fade := create_tween()
	fade.tween_property(plant_pulse, "modulate:a", 0.0, 0.2)
	await fade.finished
	plant_pulse.visible = false


func _quad(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return u * u * p0 + 2.0 * u * t * p1 + t * t * p2


func _beat_slam() -> void:
	dealer.to_raise_slam()
	player_chips.pulse()
	dealer_chips.pulse()
	coward_chips.pulse()
	maniac_chips.pulse()
	await _flash_comic("TỐ!")
	await get_tree().create_timer(0.35).timeout


func _reset_table() -> void:
	_set_beat("reset")
	for hand in [coward_hand, player_hand, maniac_hand, dealer_hand]:
		for card in hand.clear_cards():
			card.queue_free()
	for child in flight.get_children():
		child.queue_free()
	if _plant_card and is_instance_valid(_plant_card):
		_plant_card.queue_free()
		_plant_card = null
	_dealt = false
	_shuffle_deck()
	dealer.set_stage(0, false)
	_set_beat("idle")


func _flash_comic(text: String) -> void:
	comic.text = text
	comic.visible = true
	comic.modulate.a = 0.0
	comic.scale = Vector2(0.7, 0.7)
	comic.pivot_offset = comic.size * 0.5
	if _comic_tween and _comic_tween.is_valid():
		_comic_tween.kill()
	_comic_tween = create_tween()
	_comic_tween.tween_property(comic, "modulate:a", 1.0, 0.06)
	_comic_tween.parallel().tween_property(comic, "scale", Vector2(1.08, 1.08), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_comic_tween.tween_interval(0.28)
	_comic_tween.tween_property(comic, "modulate:a", 0.0, 0.12)
	await _comic_tween.finished
	comic.visible = false


# ---------------------------------------------------------------- hit-stop / camera

func _hit_stop(duration_s: float) -> void:
	_on_hit_stop_requested(duration_s)


func _on_hit_stop_requested(duration_s: float) -> void:
	var until := Time.get_ticks_msec() + int(round(duration_s * 1000.0))
	_hit_stop_until_msec = maxi(_hit_stop_until_msec, until)
	if not _hit_stop_active:
		_hit_stop_active = true
		_prev_time_scale = Engine.time_scale if Engine.time_scale > HIT_STOP_EPSILON else 1.0
		Engine.time_scale = 0.0
		dealer.idle_paused = true
		coward.idle_paused = true
		maniac.idle_paused = true


func _update_hit_stop(now_msec: int) -> void:
	if _hit_stop_active and now_msec >= _hit_stop_until_msec:
		Engine.time_scale = _prev_time_scale
		_hit_stop_active = false
		dealer.idle_paused = false
		coward.idle_paused = false
		maniac.idle_paused = false


func _on_camera_punch_requested(zoom_to: float, in_s: float, hold_s: float, out_s: float) -> void:
	if _cam_zoom_tween and _cam_zoom_tween.is_valid():
		_cam_zoom_tween.kill()
	_cam_zoom_tween = create_tween()
	_cam_zoom_tween.tween_property(camera, "zoom", Vector2.ONE * zoom_to, in_s) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if hold_s > 0.0:
		_cam_zoom_tween.tween_interval(hold_s)
	_cam_zoom_tween.tween_property(camera, "zoom", Vector2.ONE, out_s) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _on_screen_shake_requested(amplitude_px: float, duration_s: float) -> void:
	_shake_amplitude = amplitude_px
	_shake_duration = duration_s
	_shake_time = 0.0
	_shake_seed = randf() * 100.0


func _update_shake(wall_dt: float) -> void:
	if _shake_duration <= 0.0:
		return
	_shake_time += wall_dt
	if _shake_time >= _shake_duration:
		_shake_duration = 0.0
		camera.offset = Vector2.ZERO
		return
	var k := _shake_time / _shake_duration
	var amp := _shake_amplitude * exp(-4.0 * k)
	var phase := (_shake_time + _shake_seed) * TAU * 30.0
	camera.offset = Vector2(sin(phase), cos(phase * 1.37)) * amp


# ---------------------------------------------------------------- walkthrough capture

func _run_walkthrough() -> void:
	await get_tree().create_timer(0.6).timeout
	await _capture("table_layout")
	_enqueue("deal")
	await _wait_idle()
	await _capture("dealt_hands")
	_enqueue("peek")
	await get_tree().create_timer(0.62).timeout
	await _capture("peek")
	await _wait_idle()
	_enqueue("plant")
	await get_tree().create_timer(0.32).timeout
	await _capture("plant_zero")
	await _wait_idle()
	_enqueue("showdown")
	await get_tree().create_timer(1.42).timeout
	await _capture("showdown_flip")
	await _wait_idle()
	_enqueue("slam")
	await get_tree().create_timer(0.18).timeout
	await _capture("to_slam")
	await _wait_idle()
	if _walkthrough:
		await get_tree().create_timer(0.4).timeout
		get_tree().quit()


func _wait_idle() -> void:
	while _busy or not _queue.is_empty():
		await get_tree().process_frame
	await get_tree().create_timer(0.15).timeout


func _capture(name: String) -> void:
	if _capture_dir == "":
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var img: Image = get_viewport().get_texture().get_image()
	if img:
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		img.save_png(_capture_dir.path_join("%s.png" % name))
