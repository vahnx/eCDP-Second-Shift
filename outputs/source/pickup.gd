extends "res://shift.gd"

const FOOD = preload("res://en/r_pickup_food.png")
const STEEL = Color("6188a2")
const EDGE = Color("243e60")
const PAPER = Color("fff7e6")
const PICKUP_WORDS = ["Pickup", "Order %d   /   5", "In the bag", "Clear", "Serve", "Pickup complete", "Home", "Back"]

func words():
	return PICKUP_WORDS

func draw():
	g.draw_texture_rect(g.picture("r_rush_front"), Rect2(0, 54, 512, 330), false)
	g.draw_texture(g.picture("x_floor"), Vector2(0, 384))
	g.draw_rect(Rect2(0, 0, 512, 54), EDGE)
	g.draw_rect(Rect2(0, 52, 512, 4), STEEL)
	title_text("Pickup", Rect2(72, 2, 368, 49), 32, PAPER)
	g.draw_texture_rect(g.picture("r_small_pickup"), Rect2(16, 3, 48, 48), false)
	g.draw_rect(Rect2(0, 318, 512, 49), Color("a0bbcc"))
	g.draw_rect(Rect2(0, 318, 512, 5), Color("d7e9ed"))
	g.draw_rect(Rect2(0, 348, 512, 19), STEEL)
	g.draw_rect(Rect2(0, 367, 512, 17), EDGE)

	if g.state == "packed":
		draw_results()
	else:
		draw_order()

func draw_order():
	receipt(Rect2(16, 74, 280, 239), g.filled("Order %d   /   5", [g.round_no+1]), true)
	for i in g.ticket.size():
		var y = 132+i*55
		food(g.ticket[i], Rect2(31, y+1, 42, 42))
		say(g.items[g.ticket[i]], Rect2(84, y, 194, 44), 23, INK, 2, "l")
		if i < g.ticket.size()-1:
			g.draw_line(Vector2(33, y+49), Vector2(280, y+49), Color("dbcbb5"), 1)

	var bag_area := Rect2(312, 74, 184, 239)
	panel(bag_area, Color("dce8ed"), STEEL)
	g.draw_texture_rect(g.picture("r_rush_bag"), Rect2(350, 95, 108, 100), false)
	title_text("In the bag", Rect2(317, 200, 174, 38), 21, EDGE)
	for i in 3:
		var slot := Rect2(322+i*56, 245, 52, 48)
		panel(slot, Color("f8fbfc"), STEEL)
		if i < g.packed.size():
			food(g.packed[i], slot.grow(-4))

	for i in g.items.size():
		var card := Rect2(16+244*(i%2), 390+90*(i/2), 236, 78)
		var pressed: bool = g.held and card.has_point(g.origin) and card.has_point(g.pos) and g.packed.size() < 3
		panel(card, Color("f5cce0") if pressed else PAPER, PINK if pressed else EDGE)
		food(i, Rect2(card.position+Vector2(8, 10), Vector2(58, 58)))
		say(g.items[i], Rect2(card.position+Vector2(70, 6), Vector2(156, 66)), 23, INK, 2, "l")
	action("Back", Rect2(18, 695, 136, 56))
	action("Clear", Rect2(166, 695, 162, 56), not g.packed.is_empty())
	action("Serve", Rect2(342, 695, 150, 56), g.packed.size() == 3, true)

func draw_results():
	receipt(Rect2(38, 74, 436, 239), "Pickup complete")
	title_text("%d / 5" % g.score, Rect2(52, 145, 408, 92), 66, EDGE, true)
	for i in 5:
		var at := Vector2(162+i*47, 271)
		var success: bool = i < g.score
		g.draw_circle(at, 15, Color("4c8b66") if success else Color("ded0bd"))
		if success:
			g.draw_polyline(PackedVector2Array([at+Vector2(-7, 0), at+Vector2(-2, 5), at+Vector2(7, -6)]), Color.WHITE, 3)
		else:
			g.draw_line(at+Vector2(-5, 0), at+Vector2(5, 0), EDGE, 2)

	draw_tray(Rect2(64, 537, 384, 108))
	g.draw_texture_rect(g.picture("r_bag_shut"), Rect2(183, 398, 146, 247), false)
	action("Back", Rect2(18, 695, 136, 56))
	action("Home", Rect2(235, 695, 253, 56), true, true)

func receipt(rect: Rect2, label: String, live := false):
	panel(rect, PAPER, Color("9b866d"))
	g.draw_rect(Rect2(rect.position+Vector2(3, 3), Vector2(rect.size.x-6, 49)), Color("ebd5bb"))
	title_text(label, Rect2(rect.position+Vector2(9, 4), Vector2(rect.size.x-18, 45)), 25, EDGE, live)

func draw_tray(rect: Rect2):
	panel(rect, Color("bd4160"), Color("752839"))
	g.draw_rect(rect.grow(-9), Color("df6b80"))
	g.draw_rect(rect.grow(-15), Color("c65370"))

func panel(rect: Rect2, fill: Color, border: Color):
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.anti_aliasing = false
	style.shadow_color = Color("182a46a0")
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 3)
	g.draw_style_box(style, rect)

func title_text(label: String, rect: Rect2, size: int, color: Color, live := false):
	say(label, rect, size, color, 1, "c", live, round_font())

func action(label: String, rect: Rect2, enabled := true, primary := false):
	var active := primary and enabled
	panel(rect, Color("ffe3a1") if active else PAPER if enabled else Color("d0dce2"), PINK if active else EDGE)
	title_text(label, rect.grow(-4), 24, EDGE if enabled else Color("4a6075"))

func food(id: int, rect: Rect2):
	var size := minf(rect.size.x, rect.size.y)
	var square := Rect2(rect.get_center()-Vector2.ONE*size/2, Vector2.ONE*size)
	g.draw_texture_rect_region(FOOD, square, Rect2(32*id, 0, 32, 32))
