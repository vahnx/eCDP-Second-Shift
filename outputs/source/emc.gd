extends "res://act.gd"
# Egg McMuffin. The fields are explained in act.gd; the trays and tongs come from burger.gd.
# Order, areas, points and hint costs are from ecdp-rust (see RUST-REFERENCE.md), mirrored like the burgers.
# It was played to the end on the supplied game and the points matched after every step.

const B = preload("res://burger.gd")

static func table():
	var egg = ["z_egg",Vector2(16,114)]
	var slice = ["z_cbac",Vector2(26,104)]
	var looks = [Vector2(30,26),Vector2(30,30),Vector2(30,28),Vector2(30,20),Vector2(30,12),Vector2(30,24)]
	return [
		{"kind":"tap","img":"z_1","area":box(64,185,118,12),"pts":6,"cost":2,"hint":"Take a wrapping sheet from below"},
		B.tray("z_2",36,45,"MUFF",6,4),
		{"kind":"carry","img":"z_3","spr":["z_muf",Vector2(32,24)],"rest":false,"from":at(36,48),"hit":Rect2(-32,-32,64,64),"area":box(74,138,32,32),"pts":6,"cost":4,"hint":"Lay a muffin on the wrapping sheet"},
		{"kind":"tap","img":"z_4","area":box(37,61,41,17),"pts":6,"cost":3,"hint":"Tap the tray to close it"},
		B.piece("z_5",["z_chee",Vector2(26,10)],at(193,8),box(193,8,32,17),box(74,144,32,32),"Lay a cheese slice on the muffin",4).merged({"pts":6},true),
		B.tray("z_6",127,45,"EGG",6,4),
		B.tongs("z_7",egg,130,93,6,4).merged({"spr":["z_fork",Vector2(12,106)],"from":at(225,45),"pick":box(225,45,30,144),"hint":"Take an egg with the turner"},true),
		B.shut("z_7o",egg,130,93,6,3),
		{"kind":"carry","img":"z_9o","spr":egg,"from":at(154,93),"hit":B.TONGS,"area":box(74,184,24,24),"pts":7,"cost":6,"hint":"Lay the egg on the cheese"},
		B.along("z_1",["z_box",Vector2(134,36)],74,134,B.leave(1),{"finger":true,"pts":0,"cost":0,"hint":"Slide the sheet to the right"}),
		B.tray("z_10",82,71,"CBAC",7,5).merged({"enter":1}),
		B.tongs("z_11",slice,84,117,7,5).merged({"spr":["z_tongs",Vector2(30,100)],"from":at(161,140),"pick":box(161,140,30,20),"hint":"Take the Canadian bacon with the tongs"},true),
		B.shut("z_11o",slice,84,117,7,4),
		{"kind":"carry","img":"z_10o","spr":slice,"from":at(108,117),"hit":B.TONGS,"area":box(74,190,24,24),"pts":6,"cost":5,"hint":"Lay the Canadian bacon on the egg"},
		B.turned("z_top","z_14",74,116,box(74,142,32,32),"y",600,660,looks).merged({"hit":Rect2(-32,-32,64,64),"cost":4,"hint":"Turn the top half over onto the sandwich"},true),
		{"kind":"tap","img":"z_15","area":box(74,142,96,64),"film":["z_wr",11],"play":1.5,"after":"z_hlz","pts":6,"cost":2,"hint":"Tap the sandwich to wrap it"},
		{"kind":"carry","img":"z_hlz","spr":["z_pack",Vector2(46,50)],"from":at(74,142),"rows":[at(0,128).y,at(0,146).y],"hit":Rect2(-56,-50,112,84),"flick":true,
			"area":Rect2(464,384,500,384),"pts":6,"cost":3,"hint":"Slide the sandwich to the right"}
	]
