extends "res://act.gd"
# Canadian Bacon at the egg cooker. The fields are explained in act.gd.
# Order, areas, points and hint costs are from ecdp-rust (see RUST-REFERENCE.md); the points were seen on the supplied game.

static func table():
	var turner = Rect2(-84,-84,168,168)
	var tilted = Rect2(-84,-44,168,168) # the finger holds the tilted turner a little higher
	var flat = ["b_turn",Vector2(174,8)]
	var tilt = ["b_turn2",Vector2(166,22)]
	var turn = "Bring the turner to the right of the slice to turn it"
	var collect = "Collect the slices with the turner, from right to left"
	var list = [
		{"kind":"take","img":"b_0","area":box(48,180,48,48),"keep":true,"pts":6,"cost":1,"hint":"Take a tray from the shelf below"},
		{"kind":"carry","img":"b_0","spr":["b_tray",Vector2(350,50)],"from":at(48,180),"hit":Rect2(-384,-56,384,80),"area":box(128,144,100,40),
			"pts":6,"cost":1,"hint":"Put the tray in front of the egg cooker"},
		{"kind":"tap","img":"b_1","area":box(168,120,64,64),"pts":6,"cost":2,"hint":"Tap the pack to open the bacon"}
	]
	for i in 3:
		list.append({"kind":"carry","img":"b_%d" % (i+2),"spr":["b_raw",Vector2(26,14)],"from":at(168,120+2*i),"hit":Rect2(-48,-48,96,96),"slip":true,
			"area":box(156-32*i,84,32,24),"pts":6,"cost":3,"hint":"Lay a slice on the egg cooker, from right to left"})
	list.append({"kind":"count","img":"b_5","digits":"b_n","where":Vector2(246,468),"time":4,"pts":6})
	for i in 3:
		var s = {"kind":"carry","img":"b_%d" % (i+6),"spr":flat,"from":at([57,256,224][i],[93,73,73][i]),"hit":turner,"area":box(256-32*i,73,40,40),
			"glide":true,"keep":true,"film":["b_flip%d" % i,[7,7,4][i]],"play":[1.0,1.0,0.6][i],"pts":7,"cost":4,"hint":turn}
		if i==0: # still in its box
			s.merge({"img":"b_5","out":"b_6","rest":false,"pick":box(36,99,64,40),"after":"b_6"},true)
		list.append(s)
	list.append({"kind":"count","img":"b_9","still":["b_turn",at(168,120)-flat[1]],"digits":"b_n","where":Vector2(246,468),"time":4,"pts":6})
	list.append({"kind":"carry","img":"b_9","spr":tilt,"rest":flat,"from":at(168,120),"pick":box(168,120,84,84),"hit":tilted,"area":box(256,68,40,40),
		"glide":true,"keep":true,"film":["b_pile0",8],"play":1.4,"pts":7,"cost":4,"hint":collect})
	list.append({"kind":"carry","img":"b_10","spr":tilt,"from":at(224,68),"pick":box(256,88,84,84).merge(box(224,68,84,84)),"hit":tilted,"area":box(224,68,40,40),
		"glide":true,"keep":true,"film":["b_pile1",8],"play":1.4,"pts":7,"cost":4,"hint":collect})
	list.append({"kind":"carry","img":"b_11","spr":tilt,"from":at(192,68),"pick":box(224,88,84,84).merge(box(192,68,84,84)),"hit":tilted,"area":box(192,68,40,40),
		"glide":true,"keep":true,"film":["b_pile2",4],"play":0.4,"carry_hint":true,"hint":collect})
	list.append_array([
		{"kind":"carry","img":"b_12","spr":["b_stack",Vector2(166,22)],"from":at(160,68),"hit":turner,"area":box(196,123,40,40),
			"glide":true,"after":"b_13","play":0.9,"fade":true,"pts":6,"cost":3,"hint":"Carry the bacon to the tray"},
		{"kind":"carry","img":"b_uhc","dark":true,"spr":["b_box",Vector2(50,200)],"from":at(128,148),"hit":Rect2(-80,-192,160,384),"slip":true,
			"area":box(80,101,32,32),"show":at(80,71),"pts":6,"cost":2,"hint":"Slide the tray into the empty CBAC shelf"},
		{"kind":"tap","img":"b_uhc2","area":box(69,58,64,16),"pts":5,"cost":1,"hint":"Tap the CBAC timer"}
	])
	return list
