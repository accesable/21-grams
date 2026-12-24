extends Node2D
## Demon Dealer animation demo: stages 1-4 + "Tố!" slam with hit-stop, camera punch-in and shake.

const HIT_STOP_EPSILON := 0.0001

@onready var puppet: Node2D = $StageAnchor/CharacterPuppet
@onready var camera: Camera2D = $Camera2D
@onready var stage_label: Label = %StageLabel
@onready var mood_label: Label = %MoodLabel
@onready var stage_buttons: Array[Button] = [%Stage1Button, %Stage2Button, %Stage3Button, %Stage4Button]
@onready var slam_button: Button = %SlamButton

var _cam_zoom_tween: Tween
var _shake_time := 0.0
var _shake_duration := 0.0
var _shake_amplitude := 0.0
var _shake_seed := 0.0
var _last_ticks_msec: int = 0

var _hit_stop_until_msec: int = 0
var _hit_stop_active := false
var _prev_time_scale := 1.0


func _ready() -> void:
	for i in stage_buttons.size():
		stage_buttons[i].pressed.connect(_on_stage_pressed.bind(i))
	slam_button.pressed.connect(_on_slam_pressed)
	puppet.stage_changed.connect(_on_stage_changed)
	puppet.hit_stop_requested.connect(_on_hit_stop_requested)
	puppet.camera_punch_requested.connect(_on_camera_punch_requested)
	puppet.screen_shake_requested.connect(_on_screen_shake_requested)
	_last_ticks_msec = Time.get_ticks_msec()
	puppet.set_stage(0, false)
	_refresh_hud()
	# Keep keyboard focus off the buttons so Space/Enter always mean "Tố!".
	get_viewport().gui_release_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key := event as InputEventKey
	match key.keycode:
		KEY_1, KEY_KP_1:
			_on_stage_pressed(0)
		KEY_2, KEY_KP_2:
			_on_stage_pressed(1)
		KEY_3, KEY_KP_3:
			_on_stage_pressed(2)
		KEY_4, KEY_KP_4:
			_on_stage_pressed(3)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_on_slam_pressed()
		_:
			return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	var wall_dt := float(now - _last_ticks_msec) / 1000.0
	_last_ticks_msec = now
	_update_shake(wall_dt)
	_update_hit_stop(now)


func _exit_tree() -> void:
	# Never leave the engine frozen if the scene closes mid hit-stop.
	if _hit_stop_active:
		Engine.time_scale = _prev_time_scale
		_hit_stop_active = false


# ---------------------------------------------------------------- actions

func _on_stage_pressed(index: int) -> void:
	puppet.set_stage(index)


func _on_slam_pressed() -> void:
	puppet.to_raise_slam()


func _on_stage_changed(_index: int, _id: String) -> void:
	_refresh_hud()


func _refresh_hud() -> void:
	var idx: int = puppet.current_stage
	stage_label.text = "Stage %d · %s" % [idx + 1, puppet.get_stage_label()]
	mood_label.text = puppet.get_stage_mood()
	for i in stage_buttons.size():
		stage_buttons[i].set_pressed_no_signal(i == idx)


# ---------------------------------------------------------------- hit-stop

## Freeze via Engine.time_scale. Recovery uses wall-clock ticks (Time.get_ticks_msec),
## which time_scale cannot slow down, so the freeze always ends.
func _on_hit_stop_requested(duration_s: float) -> void:
	var until := Time.get_ticks_msec() + int(round(duration_s * 1000.0))
	_hit_stop_until_msec = maxi(_hit_stop_until_msec, until)
	if not _hit_stop_active:
		_hit_stop_active = true
		_prev_time_scale = Engine.time_scale if Engine.time_scale > HIT_STOP_EPSILON else 1.0
		Engine.time_scale = 0.0
		puppet.idle_paused = true


func _update_hit_stop(now_msec: int) -> void:
	if _hit_stop_active and now_msec >= _hit_stop_until_msec:
		Engine.time_scale = _prev_time_scale
		_hit_stop_active = false
		puppet.idle_paused = false


# ---------------------------------------------------------------- camera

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
	# Shake advances on wall-clock time so it stays visible through the hit-stop freeze.
	_shake_time += wall_dt
	if _shake_time >= _shake_duration:
		_shake_duration = 0.0
		camera.offset = Vector2.ZERO
		return
	var k := _shake_time / _shake_duration
	var amp := _shake_amplitude * exp(-4.0 * k)  # exponential decay
	var phase := (_shake_time + _shake_seed) * TAU * 30.0  # 30 Hz
	camera.offset = Vector2(sin(phase), cos(phase * 1.37)) * amp
