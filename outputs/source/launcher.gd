extends RefCounted

const PORTRAIT = Vector2i(512, 768)
const LANDSCAPE = Vector2i(960, 540)
const ART = [
	preload("res://launcher/portrait.webp"),
	preload("res://launcher/landscape.webp"),
]
const BUTTONS = [
	[Rect2(18, 384, 235, 256), Rect2(263, 391, 226, 244),
	 Rect2(22, 658, 228, 76), Rect2(263, 658, 226, 76)],
	[Rect2(404, 74, 257, 287), Rect2(673, 76, 255, 280),
	 Rect2(404, 377, 256, 81), Rect2(673, 377, 255, 81)],
]
const LABELS = [
	[Rect2(40, 542, 192, 42), Rect2(283, 542, 184, 42),
	 Rect2(119, 673, 122, 45), Rect2(368, 673, 110, 45),
	 Rect2(43, 587, 185, 34), Rect2(282, 587, 186, 34)],
	[Rect2(424, 246, 217, 47), Rect2(693, 246, 215, 47),
	 Rect2(508, 391, 143, 48), Rect2(778, 392, 140, 48),
	 Rect2(424, 298, 217, 36), Rect2(693, 298, 215, 36)],
]
const KEYS = ["Original", "Modern", "Sound Test"]
const CAPTIONS = ["Classic training", "New stations"]
const ACTIONS = ["main", "modern", "sound", "langs"]

var game
var keyboard_focus := -1
var pressed_tile := -1

func _init(owner):
	game = owner

func adapt():
	var window: Window = game.get_window()
	var target := LANDSCAPE if window.size.x > window.size.y else PORTRAIT
	if window.content_scale_size != target:
		pressed_tile = -1
		window.content_scale_size = target
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	game.queue_redraw()

func variant() -> int:
	return int(game.get_window().content_scale_size == LANDSCAPE)

func offset() -> Vector2:
	var canvas := Vector2(game.get_window().content_scale_size)
	return ((game.get_viewport_rect().size - canvas) / 2.0).floor()

func button_rect(index: int) -> Rect2:
	var rect: Rect2 = BUTTONS[variant()][index]
	rect.position += offset()
	return rect

func tile_at(point: Vector2) -> int:
	for index in ACTIONS.size():
		if button_rect(index).has_point(point):
			return index
	return -1

func key(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_accept", false, true):
		activate(maxi(keyboard_focus, 0))
		return true
	for action in ["ui_left", "ui_right", "ui_up", "ui_down", "ui_focus_next", "ui_focus_prev"]:
		if event.is_action_pressed(action):
			keyboard_focus = 0 if keyboard_focus < 0 else move_focus(action)
			game.queue_redraw()
			return true
	return false

func move_focus(action: String) -> int:
	match action:
		"ui_left", "ui_right":
			return (keyboard_focus & 2) + int(action == "ui_right")
		"ui_up", "ui_down":
			return (keyboard_focus & 1) + (2 if action == "ui_down" else 0)
		"ui_focus_prev":
			return posmod(keyboard_focus - 1, ACTIONS.size())
	return (keyboard_focus + 1) % ACTIONS.size()

func activate(index: int):
	if index < 2:
		game.sound.play(0, 1, 1)
	var target: String = ACTIONS[index]
	if target == "main" and not game.film.seen:
		target = "opening"
	keyboard_focus = -1
	pressed_tile = -1
	game.go(target)

func draw():
	var index := variant()
	var canvas := Vector2(LANDSCAPE if index == 1 else PORTRAIT)
	var art: Texture2D = ART[index]
	var outer := Rect2(Vector2.ZERO, game.get_viewport_rect().size)
	var center := Rect2(offset(), canvas)
	if outer != center:
		# Keep the menu art proportional on screens with extra width or height.
		game.draw_rect(outer, Color("244a76"))
	game.draw_texture_rect(art, center, false)
	var titles: Array = KEYS.map(game.translated)
	titles.append(game.languages[game.lang])
	for caption in CAPTIONS:
		titles.append(game.translated(caption))
	var sizes := [32, 32, 22, 22, 19, 19]
	for label in titles.size():
		var slot: Rect2 = LABELS[index][label]
		slot.position += center.position
		draw_label(titles[label], slot, sizes[label], label)
	if keyboard_focus >= 0 or pressed_tile >= 0:
		var active := pressed_tile if pressed_tile >= 0 else keyboard_focus
		var outline := StyleBoxFlat.new()
		outline.bg_color = Color(0.84, 0.0, 0.44, 0.12 if pressed_tile >= 0 else 0.0)
		outline.border_color = Color("b90060")
		outline.set_border_width_all(3)
		outline.set_corner_radius_all(12)
		game.draw_style_box(outline, button_rect(active).grow(-5))

func draw_label(value: String, slot: Rect2, size: int, index: int):
	var font: Font = game.font
	while size > 10 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > slot.size.x - 3:
		size -= 1
	var baseline := slot.get_center().y + (font.get_ascent(size) - font.get_descent(size)) / 2.0
	var color := Color("57456b") if index in [0, 4] else Color("354363")
	game.draw_string(font, Vector2(slot.position.x, baseline), value, HORIZONTAL_ALIGNMENT_CENTER, slot.size.x, size, color)
