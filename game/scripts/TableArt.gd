class_name TableArt
extends RefCounted
## Drop-in PNG loader plus procedural cel-shaded fallbacks for the table sandbox.
## Missing files never rewrite call sites: load_or_make() returns a Texture2D either way.

const INK := Color(0.07, 0.05, 0.06, 1.0)
const IVORY := Color(0.93, 0.89, 0.80, 1.0)
const GOLD := Color(0.78, 0.62, 0.28, 1.0)
const GOLD_HI := Color(0.93, 0.80, 0.42, 1.0)
const EMERALD := Color(0.07, 0.32, 0.22, 1.0)
const EMERALD_DK := Color(0.04, 0.20, 0.14, 1.0)
const EMERALD_HI := Color(0.12, 0.42, 0.28, 1.0)
const VELVET := Color(0.28, 0.07, 0.10, 1.0)
const VELVET_DK := Color(0.14, 0.03, 0.05, 1.0)
const WOOD := Color(0.28, 0.16, 0.09, 1.0)
const WOOD_HI := Color(0.42, 0.26, 0.14, 1.0)
const CYAN := Color(0.45, 0.92, 1.0, 1.0)
const AMBER := Color(1.0, 0.72, 0.32, 1.0)
const SKIN := Color(0.86, 0.70, 0.58, 1.0)
const SKIN_SH := Color(0.70, 0.52, 0.42, 1.0)

const CARD_W := 92
const CARD_H := 128


static func load_or_make(path: String, maker: Callable) -> Texture2D:
	if path != "" and ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			return tex
	return maker.call() as Texture2D


static func first_existing(paths: Array[String]) -> String:
	for p in paths:
		if ResourceLoader.exists(p):
			return p
	return ""


static func tex_from_image(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)


static func blank(w: int, h: int, color: Color = Color(0, 0, 0, 0)) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return img


# ---------------------------------------------------------------- raster helpers

static func set_px(img: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	if c.a >= 0.999:
		img.set_pixel(x, y, c)
		return
	if c.a <= 0.001:
		return
	var dst := img.get_pixel(x, y)
	var out_a := c.a + dst.a * (1.0 - c.a)
	if out_a <= 0.001:
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		return
	var r := (c.r * c.a + dst.r * dst.a * (1.0 - c.a)) / out_a
	var g := (c.g * c.a + dst.g * dst.a * (1.0 - c.a)) / out_a
	var b := (c.b * c.a + dst.b * dst.a * (1.0 - c.a)) / out_a
	img.set_pixel(x, y, Color(r, g, b, out_a))


static func fill_rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			set_px(img, xx, yy, c)


static func fill_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	var x0 := int(floor(cx - rx - 1.0))
	var x1 := int(ceil(cx + rx + 1.0))
	var y0 := int(floor(cy - ry - 1.0))
	var y1 := int(ceil(cy + ry + 1.0))
	var rx2 := maxf(rx * rx, 0.0001)
	var ry2 := maxf(ry * ry, 0.0001)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx := (float(x) + 0.5 - cx)
			var dy := (float(y) + 0.5 - cy)
			if (dx * dx) / rx2 + (dy * dy) / ry2 <= 1.0:
				set_px(img, x, y, c)


static func stroke_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color, thickness: float = 2.0) -> void:
	var x0 := int(floor(cx - rx - thickness - 1.0))
	var x1 := int(ceil(cx + rx + thickness + 1.0))
	var y0 := int(floor(cy - ry - thickness - 1.0))
	var y1 := int(ceil(cy + ry + thickness + 1.0))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx := (float(x) + 0.5 - cx) / maxf(rx, 0.001)
			var dy := (float(y) + 0.5 - cy) / maxf(ry, 0.001)
			var d := sqrt(dx * dx + dy * dy)
			var edge := thickness / maxf(minf(rx, ry), 1.0)
			if absf(d - 1.0) <= edge:
				set_px(img, x, y, c)


static func fill_circle(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	fill_ellipse(img, cx, cy, r, r, c)


static func stroke_circle(img: Image, cx: float, cy: float, r: float, c: Color, thickness: float = 2.0) -> void:
	stroke_ellipse(img, cx, cy, r, r, c, thickness)


static func fill_poly(img: Image, pts: PackedVector2Array, c: Color) -> void:
	if pts.size() < 3:
		return
	var min_y := pts[0].y
	var max_y := pts[0].y
	for p in pts:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	var y0 := int(floor(min_y))
	var y1 := int(ceil(max_y))
	for y in range(y0, y1 + 1):
		var scan := float(y) + 0.5
		var xs: Array[float] = []
		for i in pts.size():
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			if (a.y <= scan and b.y > scan) or (b.y <= scan and a.y > scan):
				var t := (scan - a.y) / (b.y - a.y)
				xs.append(a.x + t * (b.x - a.x))
		xs.sort()
		var i := 0
		while i + 1 < xs.size():
			var xa := int(ceil(xs[i] - 0.5))
			var xb := int(floor(xs[i + 1] - 0.5))
			for x in range(xa, xb + 1):
				set_px(img, x, y, c)
			i += 2


static func stroke_poly(img: Image, pts: PackedVector2Array, c: Color, thickness: float = 2.0, closed: bool = true) -> void:
	if pts.size() < 2:
		return
	var last := pts.size() if closed else pts.size() - 1
	for i in last:
		stroke_line(img, pts[i], pts[(i + 1) % pts.size()], c, thickness)


static func stroke_line(img: Image, a: Vector2, b: Vector2, c: Color, thickness: float = 2.0) -> void:
	var dist := a.distance_to(b)
	var steps := maxi(int(ceil(dist)), 1)
	var r := thickness * 0.5
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(steps))
		fill_circle(img, p.x, p.y, r, c)


static func fill_round_rect(img: Image, x: float, y: float, w: float, h: float, radius: float, c: Color) -> void:
	fill_rect(img, int(x + radius), int(y), int(w - radius * 2.0), int(h), c)
	fill_rect(img, int(x), int(y + radius), int(w), int(h - radius * 2.0), c)
	fill_circle(img, x + radius, y + radius, radius, c)
	fill_circle(img, x + w - radius, y + radius, radius, c)
	fill_circle(img, x + radius, y + h - radius, radius, c)
	fill_circle(img, x + w - radius, y + h - radius, radius, c)


static func stroke_round_rect(img: Image, x: float, y: float, w: float, h: float, radius: float, c: Color, thickness: float = 2.0) -> void:
	stroke_line(img, Vector2(x + radius, y), Vector2(x + w - radius, y), c, thickness)
	stroke_line(img, Vector2(x + radius, y + h), Vector2(x + w - radius, y + h), c, thickness)
	stroke_line(img, Vector2(x, y + radius), Vector2(x, y + h - radius), c, thickness)
	stroke_line(img, Vector2(x + w, y + radius), Vector2(x + w, y + h - radius), c, thickness)
	_stroke_arc(img, x + radius, y + radius, radius, PI, PI * 1.5, c, thickness)
	_stroke_arc(img, x + w - radius, y + radius, radius, PI * 1.5, TAU, c, thickness)
	_stroke_arc(img, x + w - radius, y + h - radius, radius, 0.0, PI * 0.5, c, thickness)
	_stroke_arc(img, x + radius, y + h - radius, radius, PI * 0.5, PI, c, thickness)


static func _stroke_arc(img: Image, cx: float, cy: float, r: float, a0: float, a1: float, c: Color, thickness: float) -> void:
	var steps := maxi(int(ceil(absf(a1 - a0) * r)), 8)
	for i in steps + 1:
		var a := lerpf(a0, a1, float(i) / float(steps))
		fill_circle(img, cx + cos(a) * r, cy + sin(a) * r, thickness * 0.5, c)


static func radial_glow(w: int, h: int, color: Color, inner: float = 0.0) -> ImageTexture:
	var img := blank(w, h)
	var cx := w * 0.5
	var cy := h * 0.5
	var max_r := minf(cx, cy)
	for y in h:
		for x in w:
			var d := Vector2(float(x) + 0.5 - cx, float(y) + 0.5 - cy).length() / max_r
			var t := clampf((d - inner) / maxf(1.0 - inner, 0.001), 0.0, 1.0)
			var a := pow(1.0 - t, 2.2) * color.a
			if a > 0.01:
				img.set_pixel(x, y, Color(color.r, color.g, color.b, a))
	return tex_from_image(img)


# ---------------------------------------------------------------- environment

static func make_backdrop() -> Texture2D:
	var img := blank(1280, 720, Color(0.10, 0.07, 0.08, 1))
	# Warm wall wash
	for y in 720:
		var t := float(y) / 720.0
		var wall := Color(0.18, 0.11, 0.10, 1).lerp(Color(0.09, 0.06, 0.07, 1), t)
		for x in 1280:
			img.set_pixel(x, y, wall)
	# Paneling
	for i in 7:
		var px := 90 + i * 160
		fill_rect(img, px, 40, 132, 430, Color(0.16, 0.10, 0.09, 1))
		stroke_poly(img, PackedVector2Array([
			Vector2(px, 40), Vector2(px + 132, 40), Vector2(px + 132, 470), Vector2(px, 470)
		]), INK, 3.0)
		stroke_poly(img, PackedVector2Array([
			Vector2(px + 10, 52), Vector2(px + 122, 52), Vector2(px + 122, 458), Vector2(px + 10, 458)
		]), Color(0.32, 0.20, 0.14, 1), 2.0)
	# Center painting
	fill_round_rect(img, 500, 70, 280, 180, 8, Color(0.12, 0.08, 0.07, 1))
	stroke_round_rect(img, 500, 70, 280, 180, 8, GOLD, 4.0)
	fill_ellipse(img, 640, 160, 90, 60, Color(0.22, 0.12, 0.10, 1))
	fill_ellipse(img, 640, 168, 40, 48, Color(0.35, 0.16, 0.14, 1))
	# Wainscot
	fill_rect(img, 0, 470, 1280, 250, Color(0.12, 0.08, 0.07, 1))
	stroke_line(img, Vector2(0, 470), Vector2(1280, 470), GOLD, 3.0)
	stroke_line(img, Vector2(0, 478), Vector2(1280, 478), INK, 2.0)
	return tex_from_image(img)


static func make_curtain(left: bool) -> Texture2D:
	var w := 210
	var h := 720
	var img := blank(w, h)
	for x in w:
		var u := float(x) / float(w - 1)
		if not left:
			u = 1.0 - u
		var fold := 0.55 + 0.45 * sin(u * TAU * 3.2)
		var edge := clampf(u * 1.35, 0.0, 1.0)
		var col := VELVET_DK.lerp(VELVET, fold * edge)
		col = col.lerp(Color(0.42, 0.12, 0.14, 1), fold * 0.25)
		for y in h:
			var v := float(y) / float(h)
			var shade := col.darkened(v * 0.18)
			var alpha := 1.0 if u > 0.08 else u / 0.08
			img.set_pixel(x, y, Color(shade.r, shade.g, shade.b, alpha))
	# Gold tie
	var tx := 70 if left else 140
	fill_ellipse(img, tx, 250, 28, 16, GOLD)
	stroke_ellipse(img, tx, 250, 28, 16, INK, 2.0)
	fill_rect(img, tx - 8, 250, 16, 90, GOLD)
	stroke_line(img, Vector2(tx - 8, 250), Vector2(tx - 8, 340), INK, 2.0)
	stroke_line(img, Vector2(tx + 8, 250), Vector2(tx + 8, 340), INK, 2.0)
	return tex_from_image(img)


static func make_table() -> Texture2D:
	var w := 1180
	var h := 430
	var img := blank(w, h)
	var cx := w * 0.5
	var cy := h * 0.52
	# Wood rail
	fill_ellipse(img, cx, cy + 8, 560, 198, WOOD)
	stroke_ellipse(img, cx, cy + 8, 560, 198, INK, 5.0)
	fill_ellipse(img, cx, cy, 548, 188, GOLD)
	stroke_ellipse(img, cx, cy, 548, 188, INK, 3.0)
	# Felt
	fill_ellipse(img, cx, cy, 528, 176, EMERALD_DK)
	fill_ellipse(img, cx, cy - 6, 512, 164, EMERALD)
	fill_ellipse(img, cx, cy - 18, 470, 140, EMERALD_HI)
	stroke_ellipse(img, cx, cy, 528, 176, INK, 3.0)
	# Inner gold filigree ring
	stroke_ellipse(img, cx, cy, 470, 148, GOLD_HI, 2.0)
	stroke_ellipse(img, cx, cy, 456, 140, GOLD, 1.5)
	# Simple filigree ticks
	for i in 24:
		var a := TAU * float(i) / 24.0
		var p0 := Vector2(cx + cos(a) * 500.0, cy + sin(a) * 160.0)
		var p1 := Vector2(cx + cos(a) * 528.0, cy + sin(a) * 176.0)
		stroke_line(img, p0, p1, GOLD_HI, 2.0)
	return tex_from_image(img)


static func make_shoe() -> Texture2D:
	var img := blank(150, 96)
	fill_round_rect(img, 8, 18, 134, 68, 8, WOOD)
	fill_round_rect(img, 14, 24, 122, 28, 6, WOOD_HI)
	stroke_round_rect(img, 8, 18, 134, 68, 8, INK, 3.0)
	stroke_round_rect(img, 18, 30, 114, 18, 4, GOLD, 2.0)
	# Card slot
	fill_rect(img, 28, 34, 94, 10, Color(0.08, 0.06, 0.05, 1))
	stroke_line(img, Vector2(28, 34), Vector2(122, 34), GOLD_HI, 1.5)
	return tex_from_image(img)


static func make_candelabra() -> Texture2D:
	var img := blank(120, 210)
	# Base and stem
	fill_ellipse(img, 60, 196, 34, 10, GOLD)
	stroke_ellipse(img, 60, 196, 34, 10, INK, 2.0)
	fill_rect(img, 54, 92, 12, 104, GOLD)
	stroke_line(img, Vector2(54, 92), Vector2(54, 196), INK, 2.0)
	stroke_line(img, Vector2(66, 92), Vector2(66, 196), INK, 2.0)
	# Arms
	stroke_line(img, Vector2(60, 120), Vector2(22, 108), GOLD, 6.0)
	stroke_line(img, Vector2(60, 120), Vector2(98, 108), GOLD, 6.0)
	stroke_line(img, Vector2(60, 120), Vector2(22, 108), INK, 2.0)
	stroke_line(img, Vector2(60, 120), Vector2(98, 108), INK, 2.0)
	_candle(img, 60, 70)
	_candle(img, 22, 86)
	_candle(img, 98, 86)
	return tex_from_image(img)


static func _candle(img: Image, x: float, y: float) -> void:
	fill_rect(img, int(x - 6), int(y), 12, 36, IVORY)
	stroke_poly(img, PackedVector2Array([
		Vector2(x - 6, y), Vector2(x + 6, y), Vector2(x + 6, y + 36), Vector2(x - 6, y + 36)
	]), INK, 2.0)
	fill_ellipse(img, x, y - 8, 6, 12, AMBER)
	fill_ellipse(img, x, y - 10, 3, 7, Color(1.0, 0.92, 0.55, 1))
	stroke_ellipse(img, x, y - 8, 6, 12, INK, 1.5)


static func make_soul_chip() -> Texture2D:
	var img := blank(54, 54)
	fill_circle(img, 27, 27, 24, Color(0.10, 0.28, 0.34, 1))
	fill_circle(img, 27, 27, 20, Color(0.18, 0.55, 0.64, 1))
	fill_circle(img, 27, 24, 16, CYAN)
	stroke_circle(img, 27, 27, 24, INK, 3.0)
	stroke_circle(img, 27, 27, 16, Color(0.85, 0.98, 1.0, 1), 2.0)
	# Inner gram mark
	fill_circle(img, 27, 27, 5, Color(0.08, 0.22, 0.28, 1))
	return tex_from_image(img)


static func make_vignette() -> Texture2D:
	var img := blank(1280, 720)
	var cx := 640.0
	var cy := 360.0
	for y in 720:
		for x in 1280:
			var dx := (float(x) - cx) / 640.0
			var dy := (float(y) - cy) / 360.0
			var d := sqrt(dx * dx * 0.85 + dy * dy)
			var a := clampf((d - 0.62) / 0.55, 0.0, 1.0)
			a = a * a * 0.72
			if a > 0.01:
				img.set_pixel(x, y, Color(0.02, 0.01, 0.02, a))
	return tex_from_image(img)


static func make_shadow() -> Texture2D:
	return radial_glow(96, 48, Color(0.02, 0.02, 0.03, 0.55), 0.05)


# ---------------------------------------------------------------- cards

static func make_card_back() -> Texture2D:
	var img := blank(CARD_W, CARD_H)
	fill_round_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, 8, Color(0.10, 0.08, 0.12, 1))
	stroke_round_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, 8, INK, 3.0)
	stroke_round_rect(img, 7, 7, CARD_W - 14, CARD_H - 14, 6, GOLD, 2.0)
	stroke_round_rect(img, 12, 12, CARD_W - 24, CARD_H - 24, 4, GOLD_HI, 1.5)
	# Diamond lattice
	for i in 4:
		for j in 5:
			var cx := 22.0 + float(i) * 16.0
			var cy := 24.0 + float(j) * 18.0
			fill_poly(img, PackedVector2Array([
				Vector2(cx, cy - 6), Vector2(cx + 5, cy), Vector2(cx, cy + 6), Vector2(cx - 5, cy)
			]), Color(0.22, 0.16, 0.12, 1))
	fill_poly(img, PackedVector2Array([
		Vector2(46, 48), Vector2(62, 64), Vector2(46, 80), Vector2(30, 64)
	]), GOLD)
	stroke_poly(img, PackedVector2Array([
		Vector2(46, 48), Vector2(62, 64), Vector2(46, 80), Vector2(30, 64)
	]), INK, 2.0)
	return tex_from_image(img)


static func make_card_front() -> Texture2D:
	var img := blank(CARD_W, CARD_H)
	fill_round_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, 8, IVORY)
	stroke_round_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, 8, INK, 3.0)
	stroke_round_rect(img, 6, 6, CARD_W - 12, CARD_H - 12, 6, Color(0.72, 0.62, 0.42, 1), 1.5)
	return tex_from_image(img)


static func make_plant_overlay() -> Texture2D:
	var img := blank(CARD_W, CARD_H)
	fill_round_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, 8, Color(0.86, 0.94, 0.96, 1))
	stroke_round_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, 8, Color(0.12, 0.38, 0.46, 1), 3.0)
	stroke_round_rect(img, 6, 6, CARD_W - 12, CARD_H - 12, 6, CYAN, 2.0)
	# Big cyan 0
	stroke_ellipse(img, 46, 64, 18, 26, Color(0.10, 0.42, 0.52, 1), 5.0)
	stroke_ellipse(img, 46, 64, 18, 26, CYAN, 3.0)
	return tex_from_image(img)


static func make_suit_pip(suit: String, color: Color) -> Texture2D:
	var img := blank(28, 28)
	_draw_suit(img, 14, 14, 11, suit, color)
	return tex_from_image(img)


static func _draw_suit(img: Image, cx: float, cy: float, s: float, suit: String, color: Color) -> void:
	match suit:
		"H":
			fill_circle(img, cx - s * 0.38, cy - s * 0.18, s * 0.42, color)
			fill_circle(img, cx + s * 0.38, cy - s * 0.18, s * 0.42, color)
			fill_poly(img, PackedVector2Array([
				Vector2(cx - s * 0.78, cy - s * 0.05),
				Vector2(cx + s * 0.78, cy - s * 0.05),
				Vector2(cx, cy + s * 0.85)
			]), color)
		"D":
			fill_poly(img, PackedVector2Array([
				Vector2(cx, cy - s), Vector2(cx + s * 0.72, cy), Vector2(cx, cy + s), Vector2(cx - s * 0.72, cy)
			]), color)
		"S":
			fill_circle(img, cx - s * 0.34, cy + s * 0.05, s * 0.40, color)
			fill_circle(img, cx + s * 0.34, cy + s * 0.05, s * 0.40, color)
			fill_poly(img, PackedVector2Array([
				Vector2(cx - s * 0.72, cy + s * 0.12),
				Vector2(cx + s * 0.72, cy + s * 0.12),
				Vector2(cx, cy - s * 0.95)
			]), color)
			fill_poly(img, PackedVector2Array([
				Vector2(cx - s * 0.18, cy + s * 0.35),
				Vector2(cx + s * 0.18, cy + s * 0.35),
				Vector2(cx + s * 0.28, cy + s * 0.95),
				Vector2(cx - s * 0.28, cy + s * 0.95)
			]), color)
		_:
			fill_circle(img, cx, cy - s * 0.38, s * 0.36, color)
			fill_circle(img, cx - s * 0.40, cy + s * 0.12, s * 0.36, color)
			fill_circle(img, cx + s * 0.40, cy + s * 0.12, s * 0.36, color)
			fill_poly(img, PackedVector2Array([
				Vector2(cx - s * 0.16, cy + s * 0.28),
				Vector2(cx + s * 0.16, cy + s * 0.28),
				Vector2(cx + s * 0.26, cy + s * 0.95),
				Vector2(cx - s * 0.26, cy + s * 0.95)
			]), color)


# ---------------------------------------------------------------- side-seat busts
# 512 canvas, collar/brooch-equivalent near (256, 300) so CharacterPuppet offsets still work.

static func make_side_bust(character_id: String) -> Texture2D:
	var img := blank(512, 512)
	if character_id == "maniac":
		_draw_maniac(img)
	else:
		_draw_coward(img)
	return tex_from_image(img)


static func _draw_coward(img: Image) -> void:
	# Suit torso
	fill_poly(img, PackedVector2Array([
		Vector2(150, 300), Vector2(362, 300), Vector2(400, 470), Vector2(112, 470)
	]), Color(0.12, 0.13, 0.16, 1))
	stroke_poly(img, PackedVector2Array([
		Vector2(150, 300), Vector2(362, 300), Vector2(400, 470), Vector2(112, 470)
	]), INK, 4.0)
	# Shirt + tie
	fill_poly(img, PackedVector2Array([
		Vector2(214, 300), Vector2(298, 300), Vector2(286, 430), Vector2(226, 430)
	]), Color(0.86, 0.84, 0.80, 1))
	fill_poly(img, PackedVector2Array([
		Vector2(246, 308), Vector2(266, 308), Vector2(272, 400), Vector2(256, 418), Vector2(240, 400)
	]), Color(0.28, 0.10, 0.12, 1))
	# Neck / head
	fill_rect(img, 236, 268, 40, 40, SKIN_SH)
	fill_ellipse(img, 256, 214, 78, 92, SKIN)
	stroke_ellipse(img, 256, 214, 78, 92, INK, 4.0)
	# Hair
	fill_ellipse(img, 256, 168, 82, 58, Color(0.16, 0.12, 0.10, 1))
	fill_ellipse(img, 196, 200, 28, 40, Color(0.16, 0.12, 0.10, 1))
	stroke_ellipse(img, 256, 168, 82, 58, INK, 3.0)
	# Half-mask on the viewer's left (character's right)
	fill_poly(img, PackedVector2Array([
		Vector2(178, 150), Vector2(256, 142), Vector2(250, 268), Vector2(176, 250)
	]), Color(0.90, 0.90, 0.92, 1))
	stroke_poly(img, PackedVector2Array([
		Vector2(178, 150), Vector2(256, 142), Vector2(250, 268), Vector2(176, 250)
	]), INK, 3.0)
	stroke_line(img, Vector2(200, 168), Vector2(214, 230), Color(0.55, 0.56, 0.60, 1), 2.0)
	stroke_line(img, Vector2(228, 156), Vector2(236, 210), Color(0.55, 0.56, 0.60, 1), 1.5)
	# Exposed eye + grimace
	fill_ellipse(img, 292, 206, 14, 10, Color(0.95, 0.95, 0.96, 1))
	fill_circle(img, 294, 207, 6, Color(0.18, 0.16, 0.14, 1))
	stroke_ellipse(img, 292, 206, 14, 10, INK, 2.0)
	stroke_line(img, Vector2(276, 188), Vector2(308, 192), INK, 3.0)
	stroke_line(img, Vector2(274, 248), Vector2(318, 256), INK, 3.0)
	stroke_line(img, Vector2(278, 252), Vector2(314, 250), Color(0.45, 0.18, 0.18, 1), 2.0)
	# Sweat
	fill_ellipse(img, 318, 176, 5, 8, Color(0.55, 0.82, 0.95, 0.9))
	fill_ellipse(img, 168, 188, 4, 7, Color(0.55, 0.82, 0.95, 0.9))


static func _draw_maniac(img: Image) -> void:
	# Emerald dress
	fill_poly(img, PackedVector2Array([
		Vector2(156, 304), Vector2(356, 304), Vector2(408, 478), Vector2(104, 478)
	]), Color(0.08, 0.38, 0.26, 1))
	stroke_poly(img, PackedVector2Array([
		Vector2(156, 304), Vector2(356, 304), Vector2(408, 478), Vector2(104, 478)
	]), INK, 4.0)
	fill_poly(img, PackedVector2Array([
		Vector2(176, 318), Vector2(336, 318), Vector2(360, 400), Vector2(152, 400)
	]), Color(0.12, 0.48, 0.32, 1))
	# Gold chains
	stroke_line(img, Vector2(210, 312), Vector2(256, 348), GOLD_HI, 3.0)
	stroke_line(img, Vector2(302, 312), Vector2(256, 348), GOLD_HI, 3.0)
	stroke_line(img, Vector2(200, 330), Vector2(312, 330), GOLD, 2.0)
	fill_circle(img, 256, 350, 6, GOLD_HI)
	# Neck / head
	fill_rect(img, 236, 268, 40, 40, SKIN_SH)
	fill_ellipse(img, 256, 214, 74, 90, SKIN)
	stroke_ellipse(img, 256, 214, 74, 90, INK, 4.0)
	# Hair
	fill_ellipse(img, 256, 160, 86, 62, Color(0.28, 0.10, 0.10, 1))
	fill_ellipse(img, 188, 214, 26, 70, Color(0.28, 0.10, 0.10, 1))
	fill_ellipse(img, 324, 214, 26, 70, Color(0.28, 0.10, 0.10, 1))
	stroke_ellipse(img, 256, 160, 86, 62, INK, 3.0)
	# Half-mask on viewer's right
	fill_poly(img, PackedVector2Array([
		Vector2(256, 142), Vector2(334, 150), Vector2(336, 250), Vector2(262, 268)
	]), Color(0.90, 0.90, 0.92, 1))
	stroke_poly(img, PackedVector2Array([
		Vector2(256, 142), Vector2(334, 150), Vector2(336, 250), Vector2(262, 268)
	]), INK, 3.0)
	stroke_line(img, Vector2(300, 164), Vector2(292, 228), Color(0.55, 0.56, 0.60, 1), 2.0)
	# Exposed eye + wild grin
	fill_ellipse(img, 220, 206, 14, 10, Color(0.95, 0.95, 0.96, 1))
	fill_circle(img, 218, 207, 6, Color(0.16, 0.22, 0.18, 1))
	stroke_ellipse(img, 220, 206, 14, 10, INK, 2.0)
	stroke_line(img, Vector2(204, 188), Vector2(236, 186), INK, 3.0)
	stroke_line(img, Vector2(196, 246), Vector2(250, 258), INK, 3.0)
	fill_poly(img, PackedVector2Array([
		Vector2(200, 248), Vector2(248, 258), Vector2(242, 270), Vector2(206, 262)
	]), Color(0.55, 0.16, 0.18, 1))
