extends Node2D
## Reusable CharacterPuppet for 21 Grams.
##
## Driven by game/assets/characters/demon-dealer/puppet-spec.json:
## - origin = HeadPivot / ruby brooch anchor (canvas px [256, 300])
## - sprites: centered = false, offset = (-256, -300)
## - v1 stage PNGs are complete busts, so stage swaps change BodySprite.texture
##
## Composition (so idle_breathe never fights pops / slams):
##   final position = rest position + idle offset + action offset
##   final scale    = base scale * idle scale * action scale
## Idle is paused while a hit-stop is active (spec: "Pause during hit-stop").

signal stage_changed(stage_index: int, stage_id: String)
signal hit_stop_requested(duration_s: float)
signal camera_punch_requested(zoom_to: float, in_s: float, hold_s: float, out_s: float)
signal screen_shake_requested(amplitude_px: float, duration_s: float)

const ASSET_DIR := "res://assets/characters/demon-dealer/"
const BROOCH_OFFSET := Vector2(-256, -300)

const STAGES := [
	{"id": "stage1_masked_neutral", "file": "stage1_masked_neutral.png", "label": "Masked Neutral", "mood": "Calm, unreadable. Wings folded.", "wings": "folded"},
	{"id": "stage2_cold_disgust", "file": "stage2_cold_disgust.png", "label": "Cold Disgust", "mood": "Side-seat soul. Cold contempt. Wings folded.", "wings": "folded"},
	{"id": "stage3_monstrous_yandere", "file": "stage3_monstrous_yandere.png", "label": "Monstrous Yandere", "mood": "Player losing. Obsessed, monstrous. Wings flared.", "wings": "flared"},
	{"id": "stage4_unmasked_human", "file": "stage4_unmasked_human.png", "label": "Unmasked Human", "mood": "Player winning. The mask is gone. Wings hidden.", "wings": "hidden"},
]

# idle_breathe
const IDLE_DURATION := 2.4
const IDLE_HALF := 1.2
const IDLE_SCALE_PEAK := Vector2(0.995, 1.015)
const IDLE_Y_PEAK := -2.0

# face_pop
const POP_DURATION := 0.14

# to_raise_slam
const SLAM_DURATION := 0.42
const SLAM_HIT_STOP := 0.08
const SLAM_CAM_ZOOM := 1.08
const SLAM_CAM_IN := 0.10
const SLAM_CAM_HOLD := 0.12
const SLAM_CAM_OUT := 0.20
const SLAM_SHAKE_AMP := 6.0
const SLAM_SHAKE_DUR := 0.22
const SOUL_CYAN := Color(0.45, 0.92, 1.0, 1.0)

# stage_transition variants
const S3_HIT_STOP_AT := 0.06
const S3_HIT_STOP := 0.07
const S3_SWAP_AT := 0.13
const S3_CAM_AT := 0.20
const S4_CROSSFADE_AT := 0.15
const S4_CROSSFADE := 0.35
const S4_POP_AT := 0.50
const S1_CROSSFADE := 0.40
const FLASH_WHITE_CYAN := Color(0.917647, 0.984314, 1.0, 1.0)  # #EAFBFF

## demon-dealer keeps the 4-stage PNG kit. coward / maniac load drop-in busts or procedural art.
@export var character_id: String = "demon-dealer"
@export var idle_style: String = "dealer"

@onready var wing_sprite: Sprite2D = $WingSprite
@onready var body_sprite: Sprite2D = $BodySprite
@onready var crossfade_sprite: Sprite2D = $BodySprite/CrossfadeSprite
@onready var head_pivot: Marker2D = $HeadPivot
@onready var face_sprite: Sprite2D = $HeadPivot/FaceSprite
@onready var hand_pivot: Marker2D = $HandPivot
@onready var hand_sprite: Sprite2D = $HandPivot/HandSprite
@onready var fx_anchor: Marker2D = $FXAnchor
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var current_stage: int = 0
var idle_paused: bool = false
var is_side_seat: bool = false

var _rest_position := Vector2.ZERO
var _base_scale := Vector2.ONE
var _idle_time: float = 0.0
var _idle_offset := Vector2.ZERO
var _idle_scale := Vector2.ONE
var _action_offset := Vector2.ZERO
var _action_scale := Vector2.ONE
var _action_tween: Tween
var _transition_tween: Tween
var _flash_tween: Tween
var _transition_token: int = 0
var _textures: Array[Texture2D] = []


func _ready() -> void:
	_rest_position = position
	_base_scale = scale
	is_side_seat = character_id != "demon-dealer"
	for spr in [wing_sprite, body_sprite, crossfade_sprite, face_sprite, hand_sprite]:
		spr.centered = false
		spr.offset = BROOCH_OFFSET
	crossfade_sprite.modulate.a = 0.0
	if is_side_seat:
		_load_side_seat_art()
	else:
		for s in STAGES:
			_textures.append(load(ASSET_DIR + String(s["file"])) as Texture2D)
		body_sprite.texture = _textures[current_stage]
	_build_animation_library()
	# idle_breathe is composed in _process (see note above), so it is not played here.
	_apply_transform()


func _load_side_seat_art() -> void:
	var dir := "res://assets/characters/%s/" % character_id
	var path := TableArt.first_existing([
		dir + "bust.png",
		dir + "idle.png",
		dir + "stage1.png",
		dir + "body.png",
	])
	if path == "":
		var opened := DirAccess.open(dir)
		if opened:
			opened.list_dir_begin()
			var fname := opened.get_next()
			while fname != "":
				if fname.ends_with(".png") and not fname.contains("preview"):
					path = dir + fname
					break
				fname = opened.get_next()
	if path != "":
		body_sprite.texture = load(path) as Texture2D
	else:
		body_sprite.texture = TableArt.make_side_bust(character_id)
	wing_sprite.visible = false
	face_sprite.visible = false
	hand_sprite.visible = false


func _process(delta: float) -> void:
	if not idle_paused:
		_idle_time = fmod(_idle_time + delta, IDLE_DURATION)
	# sine_in_out ease from 0 -> 1 -> 0 across the 2.4 s loop
	var w := 0.5 - 0.5 * cos(TAU * _idle_time / IDLE_DURATION)
	if idle_style == "coward":
		var fidget := sin(_idle_time * 9.0) * 1.6 + sin(_idle_time * 17.0) * 0.7
		_idle_scale = Vector2.ONE.lerp(Vector2(1.01, 0.99), w)
		_idle_offset = Vector2(fidget, IDLE_Y_PEAK * w * 0.6)
	elif idle_style == "maniac":
		_idle_scale = Vector2.ONE.lerp(Vector2(1.02, 1.03), w)
		_idle_offset = Vector2(0.0, 3.0 * w)  # eager lean-in toward the felt
	else:
		_idle_scale = Vector2.ONE.lerp(IDLE_SCALE_PEAK, w)
		_idle_offset = Vector2(0.0, IDLE_Y_PEAK * w)
	_apply_transform()


func _apply_transform() -> void:
	position = _rest_position + _idle_offset + _action_offset
	scale = _base_scale * _idle_scale * _action_scale


## Call if the puppet is moved by its parent after _ready.
func set_rest_position(p: Vector2) -> void:
	_rest_position = p
	_apply_transform()


func get_stage_label(index: int = current_stage) -> String:
	return String(STAGES[clampi(index, 0, STAGES.size() - 1)]["label"])


func get_stage_mood(index: int = current_stage) -> String:
	return String(STAGES[clampi(index, 0, STAGES.size() - 1)]["mood"])


# ---------------------------------------------------------------- stages

## Switch to stage (0..3). Uses the spec's stage_transition variant for that stage.
func set_stage(index: int, animate: bool = true) -> void:
	if is_side_seat:
		face_pop()
		return
	index = clampi(index, 0, STAGES.size() - 1)
	if index == current_stage and animate:
		# Re-pressing the current stage still gives a small face_pop as feedback.
		face_pop()
		return
	var previous := current_stage
	current_stage = index
	_cancel_transition()
	if not animate:
		_swap_now(index)
	elif index == 2:
		_transition_to_stage3()
	elif index == 3:
		_transition_to_stage4()
	elif index == 0 and previous != 0:
		_crossfade_to(index, S1_CROSSFADE)
	else:
		# to_stage2_cold_disgust: swap + face_pop (no auto-return in the demo)
		_swap_now(index)
		face_pop()
	stage_changed.emit(current_stage, String(STAGES[current_stage]["id"]))


func _swap_now(index: int) -> void:
	body_sprite.texture = _textures[index]
	crossfade_sprite.modulate.a = 0.0


func _cancel_transition() -> void:
	_transition_token += 1
	if _transition_tween and _transition_tween.is_valid():
		_transition_tween.kill()
	crossfade_sprite.modulate.a = 0.0
	_action_offset = Vector2.ZERO


func _crossfade_to(index: int, duration: float) -> void:
	crossfade_sprite.texture = _textures[index]
	crossfade_sprite.modulate.a = 0.0
	var token := _transition_token
	_transition_tween = create_tween()
	_transition_tween.tween_property(crossfade_sprite, "modulate:a", 1.0, duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition_tween.tween_callback(func() -> void:
		if token == _transition_token:
			_swap_now(index))


func _transition_to_stage3() -> void:
	# mask crack flash -> hit-stop -> swap + squash -> camera punch + shake
	var token := _transition_token
	_flash(FLASH_WHITE_CYAN, 0.06, 0.9)
	_transition_tween = create_tween()
	_transition_tween.tween_interval(S3_HIT_STOP_AT)
	_transition_tween.tween_callback(func() -> void:
		if token == _transition_token:
			hit_stop_requested.emit(S3_HIT_STOP))
	_transition_tween.tween_interval(S3_SWAP_AT - S3_HIT_STOP_AT)
	_transition_tween.tween_callback(func() -> void:
		if token != _transition_token:
			return
		_swap_now(2)
		_kill_action()
		_action_scale = Vector2(1.08, 0.90)
		_action_tween = create_tween()
		_action_tween.tween_property(self, "_action_scale", Vector2.ONE, 0.22) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		screen_shake_requested.emit(4.0, 0.25))
	_transition_tween.tween_interval(S3_CAM_AT - S3_SWAP_AT)
	_transition_tween.tween_callback(func() -> void:
		if token == _transition_token:
			camera_punch_requested.emit(1.06, 0.15, 0.0, 0.30))


func _transition_to_stage4() -> void:
	# mask drops (short downward drift) -> crossfade -> small startle face_pop
	var token := _transition_token
	_transition_tween = create_tween()
	_transition_tween.tween_property(self, "_action_offset", Vector2(0.0, 6.0), S4_CROSSFADE_AT) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_transition_tween.tween_callback(func() -> void:
		if token == _transition_token:
			_crossfade_to(3, S4_CROSSFADE))
	_transition_tween.tween_property(self, "_action_offset", Vector2.ZERO, 0.20) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_transition_tween.tween_interval(S4_POP_AT - S4_CROSSFADE_AT - 0.20)
	_transition_tween.tween_callback(func() -> void:
		if token != _transition_token:
			return
		_kill_action()
		_action_scale = Vector2(1.03, 0.96)
		_action_tween = create_tween()
		_action_tween.tween_property(self, "_action_scale", Vector2.ONE, 0.14) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


# ---------------------------------------------------------------- reactions

func _kill_action() -> void:
	if _action_tween and _action_tween.is_valid():
		_action_tween.kill()


## face_pop: squash-and-stretch around the brooch, 0.14 s.
## keys: (0) 1,1 -> (0.05) 1.06,0.92 -> (0.10) 0.97,1.05 -> (0.14) 1,1, back_out
func face_pop() -> void:
	_kill_action()
	_action_scale = Vector2.ONE
	_action_tween = create_tween()
	_action_tween.tween_property(self, "_action_scale", Vector2(1.06, 0.92), 0.05) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_action_tween.tween_property(self, "_action_scale", Vector2(0.97, 1.05), 0.05) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_action_tween.tween_property(self, "_action_scale", Vector2.ONE, POP_DURATION - 0.10) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## to_raise_slam ("Tố!"): squash down onto the table, stretch up, settle.
## Emits hit-stop, camera punch-in and shake requests for the owning scene.
func to_raise_slam() -> void:
	_cancel_transition()
	_swap_now(current_stage)
	_kill_action()
	hit_stop_requested.emit(SLAM_HIT_STOP)
	camera_punch_requested.emit(SLAM_CAM_ZOOM, SLAM_CAM_IN, SLAM_CAM_HOLD, SLAM_CAM_OUT)
	screen_shake_requested.emit(SLAM_SHAKE_AMP, SLAM_SHAKE_DUR)
	_flash(SOUL_CYAN, 0.18, 0.55)
	_action_scale = Vector2.ONE
	_action_offset = Vector2.ZERO
	_action_tween = create_tween()
	# anticipation: rise slightly and stretch
	_action_tween.tween_property(self, "_action_scale", Vector2(0.96, 1.06), 0.06) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_action_tween.parallel().tween_property(self, "_action_offset", Vector2(0.0, -8.0), 0.06) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# impact: squash + drop
	_action_tween.tween_property(self, "_action_scale", Vector2(1.12, 0.86), 0.06) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_action_tween.parallel().tween_property(self, "_action_offset", Vector2(0.0, 10.0), 0.06) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# rebound stretch (dealer_reaction: face_pop feel)
	_action_tween.tween_property(self, "_action_scale", Vector2(0.95, 1.07), 0.10) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_action_tween.parallel().tween_property(self, "_action_offset", Vector2(0.0, -3.0), 0.10) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# settle
	_action_tween.tween_property(self, "_action_scale", Vector2.ONE, SLAM_DURATION - 0.22) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_action_tween.parallel().tween_property(self, "_action_offset", Vector2.ZERO, SLAM_DURATION - 0.22) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	animation_player.play("to_raise_slam")


func _flash(color: Color, duration: float, strength: float) -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	body_sprite.modulate = Color.WHITE.lerp(color, strength)
	_flash_tween = create_tween()
	_flash_tween.tween_property(body_sprite, "modulate", Color.WHITE, duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------- AnimationPlayer clips
# The AnimationPlayer exposes the spec's named clips for inspection / reuse.
# idle_breathe is played for reference only; the live idle is composed in _process
# so it can be paused during hit-stop and layered with pops without fighting.

func _build_animation_library() -> void:
	var lib := AnimationLibrary.new()

	var idle := Animation.new()
	idle.length = IDLE_DURATION
	idle.loop_mode = Animation.LOOP_LINEAR
	_add_value_track(idle, NodePath(".:scale"), [0.0, IDLE_HALF, IDLE_DURATION],
		[Vector2.ONE, IDLE_SCALE_PEAK, Vector2.ONE])
	_add_value_track(idle, NodePath(".:position:y"), [0.0, IDLE_HALF, IDLE_DURATION],
		[0.0, IDLE_Y_PEAK, 0.0])
	lib.add_animation("idle_breathe", idle)

	var pop := Animation.new()
	pop.length = POP_DURATION
	_add_value_track(pop, NodePath(".:scale"), [0.0, 0.05, 0.10, 0.14],
		[Vector2.ONE, Vector2(1.06, 0.92), Vector2(0.97, 1.05), Vector2.ONE])
	lib.add_animation("face_pop", pop)

	var slam := Animation.new()
	slam.length = SLAM_DURATION
	lib.add_animation("to_raise_slam", slam)

	var transition := Animation.new()
	transition.length = 0.9
	lib.add_animation("stage_transition", transition)

	if animation_player.has_animation_library(""):
		animation_player.remove_animation_library("")
	animation_player.add_animation_library("", lib)


func _add_value_track(anim: Animation, path: NodePath, times: Array, values: Array) -> void:
	var idx := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(idx, path)
	anim.value_track_set_update_mode(idx, Animation.UPDATE_CONTINUOUS)
	anim.track_set_interpolation_type(idx, Animation.INTERPOLATION_CUBIC)
	for i in times.size():
		anim.track_insert_key(idx, float(times[i]), values[i])
