extends Node2D
## Fan layout with spring interpolation. Player hands enable hover lift.

const FAN_SPREAD := 0.42
const FAN_RADIUS := 18.0
const SPRING := 14.0

@export var hover_enabled: bool = false
@export var face_up_default: bool = false
@export var fan_width: float = 220.0

var cards: Array[Node2D] = []


func _process(delta: float) -> void:
	_spring_to_fan(delta)


func add_card(card: Node2D) -> void:
	if card.get_parent() != self:
		if card.get_parent():
			card.reparent(self)
		else:
			add_child(card)
	if not cards.has(card):
		cards.append(card)
	card.hover_enabled = hover_enabled
	_assign_fan_targets()


func remove_card(card: Node2D) -> void:
	cards.erase(card)
	_assign_fan_targets()


func clear_cards() -> Array[Node2D]:
	var out: Array[Node2D] = cards.duplicate()
	cards.clear()
	return out


func top_card() -> Node2D:
	if cards.is_empty():
		return null
	return cards[cards.size() - 1]


func _assign_fan_targets() -> void:
	var n := cards.size()
	if n == 0:
		return
	var spread := FAN_SPREAD if n > 1 else 0.0
	var start := -spread * 0.5
	for i in n:
		var t := 0.5 if n == 1 else float(i) / float(n - 1)
		var ang := start + spread * t
		var x := (t - 0.5) * minf(fan_width, 36.0 * float(n + 1))
		var y := absf(t - 0.5) * FAN_RADIUS
		var card: Node2D = cards[i]
		card.set_rest(Vector2(x, y), ang)
		card.z_index = i
		card.hover_enabled = hover_enabled


func _spring_to_fan(delta: float) -> void:
	var k := 1.0 - exp(-delta * SPRING)
	for card in cards:
		if card.flying:
			continue
		card.position = card.position.lerp(card.rest_position, k)
		if not card.hover_enabled:
			card.rotation = lerp_angle(card.rotation, card.rest_rotation, k)


func hand_total() -> int:
	var aces := 0
	var total := 0
	var n := cards.size()
	for card in cards:
		if card.is_plant_zero:
			continue
		if card.rank == "A":
			aces += 1
			total += 11 if n <= 2 else 1
		else:
			total += card.hand_total_value()
	if n >= 3:
		# Aces already counted as 1; promote to 11 while staying <= 21.
		for _i in aces:
			if total + 10 <= 21:
				total += 10
	return total


func is_quac() -> bool:
	return hand_total() > 21


func is_twenty_one() -> bool:
	return hand_total() == 21
