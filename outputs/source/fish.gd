extends "res://act.gd"
# Fish Portions at the reach-in freezer and the second frier. The fields are explained in act.gd.
# Order, areas, points and hint costs are from ecdp-rust (see RUST-REFERENCE.md); the points were seen on the supplied game.

static func table():
	var basket = Rect2(-40,-50,80,148)
	var low = at(0,84).y
	var list = []
	for i in 3:
		list.append({"kind":"take","img":"p_%d" % (i+1),"area":box(184,152,64,40),"keep":true,"pts":4,"cost":1,"hint":"Take a fish portion from the box"})
		list.append({"kind":"carry","img":"p_%d" % (i+1),"spr":["p_raw",Vector2(28,14)],"from":at(184,152),"hit":Rect2(-40,-24,80,48),
			"area":box(36,72,32,64),"pts":4,"cost":2,"hint":"Put the fish portion into the basket"})
	list[-1].merge({"after":"p_4","play":0.5})
	list.append_array([
		{"kind":"carry","img":"p_4","out":"p_5","spr":["p_full",Vector2(18,44)],"rest":false,"from":at(36,72),"hit":basket,"area":leave(-1),
			"carry_hint":true,"hint":"Slide the basket left to the frier"},
		{"kind":"carry","img":"p_6","enter":-1,"spr":["p_full2",Vector2(30,44)],"from":at(216,84),"hit":basket,"low":low,"area":box(160,112,60,40),
			"pts":6,"cost":5,"hint":"Lower the basket into the oil"},
		{"kind":"tap","img":"p_7","loop":["p_bub",at(126,115),4],"area":box(168,168,48,32),"pts":6,"cost":4,"hint":"Tap the switch below the vat"},
		{"kind":"tap","img":"p_ff","loop":["p_bub",at(126,115),4],"area":box(234,27,48,48),"hint":"Tap Fast Forward"},
		{"kind":"clock","img":"p_clock","loop":["p_bub",at(126,115),4],"time":215},
		{"kind":"tap","img":"p_8","loop":["p_bub",at(126,115),4],"area":box(168,168,48,32),"pts":6,"cost":3,"hint":"Tap the flashing switch"},
		{"kind":"take","img":"p_9","loop":["p_bub",at(126,115),4],"area":box(160,134,40,74),"keep":true,"pts":6,"cost":5,"hint":"Press the basket to lift it, and keep holding"},
		{"kind":"hold","img":"p_6","spr":["p_drip",Vector2(52,18),3],"from":at(160,84),"hit":basket,"low":low,"area":box(192,96,96,96),"time":5,
			"pts":6,"cost":6,"hint":"Touch and hold basket for 5-10s."},
		{"kind":"carry","img":"p_back","spr":["p_fried",Vector2(34,44)],"from":at(160,84),"hit":basket,"low":low,"area":leave(1),
			"carry_hint":true,"hint":"Slide the basket right to the freezer"},
		{"kind":"carry","img":"p_16","enter":1,"spr":["p_fried2",Vector2(18,44)],"from":at(40,84),"hit":basket,"low":low,"area":box(46,62,32,40),"slip":true,
			"after":"p_10","play":0.5,"pts":4,"cost":2,"hint":"Hang the basket on the left"}
	])
	for i in 3:
		var pick = {"kind":"carry","img":"p_%d" % (10+i),"spr":["p_tongs",Vector2(116,12)],"from":at([150,163,164][i],[128,104,94][i]),"hit":Rect2(-112,-16,128,32),
			"glide":true,"keep":true,"area":box(90,62,20,40),"show":at(46,62),"pts":5,"cost":4,"hint":"Pick up a fish portion with the tongs"}
		if i==0:
			pick.rest = ["p_tongs0",Vector2(116,12)]
		list.append(pick)
		list.append({"kind":"carry","img":"p_%d" % [10,11,13][i],"spr":["p_grip",Vector2(156,40)],"from":at(90,62),"hit":Rect2(-112,-16,128,32),
			"glide":true,"keep":i<2,"area":box(163+i,104-10*i,40,40),"show":at(111+i,104-10*i),"pts":5,"cost":4,"hint":"Lay the fish portion on the tray"})
	list[-1].merge({"after":"p_14","play":0.5})
	list.append_array([
		{"kind":"carry","img":"p_14","out":"p_15","spr":["p_empty",Vector2(18,44)],"rest":false,"from":at(46,62),"hit":basket,"area":leave(-1),
			"carry_hint":true,"hint":"Slide the empty basket left to the frier"},
		{"kind":"carry","img":"p_6","enter":-1,"spr":["p_empty2",Vector2(30,44)],"from":at(216,84),"hit":basket,"low":low,"area":box(160,77,40,40),
			"left":at(160,77),"play":0.8,"fade":true,"pts":4,"cost":2,"hint":"Hang the basket above the vat"},
		{"kind":"carry","img":"p_uhc","dark":true,"spr":["p_box",Vector2(42,204)],"from":at(128,128),"hit":Rect2(-80,-192,160,384),"slip":true,
			"area":box(128,44,32,32),"pts":4,"cost":2,"hint":"Slide the tray into the empty FISH shelf"},
		{"kind":"tap","img":"p_uhc2","area":box(140,32,24,24),"pts":4,"cost":2,"hint":"Tap the FISH timer"}
	])
	return list

static func leave(side):
	# The strip along the left or right edge that moves on to the next station; beyond the edge counts too.
	return Rect2(-200,384,240,384) if side<0 else Rect2(472,384,240,384)
