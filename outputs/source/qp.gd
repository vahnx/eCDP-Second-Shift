extends "res://act.gd"
# Quarter Pounder (q) and Double Quarter Pounder (d). The fields are explained in act.gd; most steps come from burger.gd.
# Order, areas, points and hint costs are from ecdp-rust (see RUST-REFERENCE.md), mirrored like the other burgers.
# Both were played to the end on the supplied game and the points matched after every step.

const B = preload("res://burger.gd")

static func table(k):
	var two = k=="d"
	var bun = ["y_bun",Vector2(38,30)]
	var bun2 = ["y_bun2",Vector2(38,30)]
	var must = B.gun("q_1","u_must",22,"Put mustard on the bun")
	var ketch = B.gun("q_2","u_ketch",66,"Put ketchup on the bun")
	for s in [must,ketch]:
		s.img = s.img.replace("q",k)
		s.merge({"out":s.img+"o","after":s.img+"o","area":box(122,106,30,8),"left":at(122,106),"pts":4 if two else 5,"cost":2 if two else 3},true)
	var meat = [k+"_meat",Vector2(20,120 if two else 112)]
	var slide = {"hit":Rect2(8,-48,96,96),"span":112,"pts":4 if two else 5,"cost":1 if two else 2}
	var light = [4 if two else 5,2 if two else 3]
	var late = [5 if two else 4,4 if two else 3]
	var list = [
		{"kind":"take","img":"u_rack","area":box(203,93,40,24),"keep":true,"pts":5,"cost":1,"hint":"Take the buns from the bread cart"},
		{"kind":"carry","img":"u_rack","spr":bun,"from":at(203,93),"hit":B.BUN,"area":B.leave(1),"carry_hint":true,"hint":"Carry the buns right to the toaster"},
		{"kind":"carry","img":"u_toast","enter":1,"spr":bun,"from":at(40,93),"height":true,"hit":B.BUN,"area":box(104,7,123,14),"mark":true,
			"film":["c_in",3],"play":0.5,"pts":4,"cost":2,"hint":"Put the buns into the toaster"},
		{"kind":"tap","img":"u_go1","area":B.leave(1),"side":1,"hint":B.RIGHT},
		{"kind":"tap","img":"q_prep","enter":1,"area":box(28 if two else 91,12,56,24),"pts":4,"cost":2,"hint":"Take a box from the shelf above"},
		{"kind":"tap","img":k+"_go2","area":B.leave(-1),"side":-1,"hint":B.LEFT},
		{"kind":"wait","img":"u_toast","enter":-1,"time":4.1},
		{"kind":"carry","img":"y_out","out":"u_toast","spr":bun2,"rest":false,"from":at(107,91),"hit":B.BUN,"area":B.leave(1),"pts":4,"cost":2,"hint":"Take the toasted buns to the prep table"},
		{"kind":"carry","img":k+"_lay","enter":1,"spr":bun2,"from":at(40,91),"height":true,"hit":B.BUN,"area":box(127,134,48,24),"pts":4,"cost":2,"hint":"Lay the buns in the box"},
		must, ketch,
		{"kind":"take","img":k+"_3","area":box(155,82,34,40),"keep":true,"pts":light[0],"cost":1 if two else 2,"hint":"Take the onions with the tongs"},
		{"kind":"carry","img":k+"_3","out":k+"_3o","after":k+"_3o","spr":["q_tong",Vector2(34,104)],"rest":false,"from":at(155,82),"pick":box(155,82,34,40),"hit":Rect2(-30,-32,60,48),
			"area":box(108,178,30,16),"film":[k+"_on",4],"play":0.6,"pts":5,"cost":5,"hint":"Lay the onions on the bun"},
		B.along("q_prep",[k+"_box0",Vector2(102,50)],128,132,B.middle(200),slide.merged({"hint":"Slide the box to the right"})),
		B.piece(k+"_5",["u_pick",Vector2(14,12)],at(196,39),box(196,39,34,20),box(177,147,30,16),"Put the pickles on the bun",light[1]).merged({"pts":light[0]},true),
		B.piece(k+"_6",["q_chee",Vector2(72,22)],at(234,41),box(234,41,34,25),box(200,134,50,50),"Lay the cheese slices on the buns",light[1]).merged({"pts":light[0]},true),
		B.along("q_prep",[k+"_box1",Vector2(102,50)],200,132,B.leave(1),slide.merged({"finger":true})),
		B.tray(k+"_7",36,45,"4:1",light[0],light[1]).merged({"enter":1}),
		B.tongs(k+"_8",meat,40,93,light[0],2),
		B.shut(k+"_8o",meat,40,93,light[0],1),
		{"kind":"carry","img":k+"_9o","spr":meat,"from":at(64,93),"hit":B.TONGS,"area":box(36,176,24,24),"pts":late[0],"cost":late[1],"hint":"Lay the patty on the bun"},
		{"kind":"carry","img":k+"_10","out":k+"_10o","spr":["q_slice",Vector2(40,22)],"rest":false,"from":at(86,134),"pick":box(86,134,80,30),"hit":B.BUN,"area":box(40,134,50,50),
			"pts":late[0],"cost":late[1],"hint":"Move the cheese slice onto the patty"}
	]
	if two:
		list.append({"kind":"carry","img":"d_11","out":"d_11o","spr":["d_meat2",Vector2(42,112)],"rest":false,"from":at(14,153),"hit":B.TONGS,"area":box(36,176,24,24),"pts":5,"cost":4,"hint":"Lay the other patty on top"})
	var looks = [Vector2(40,34),Vector2(28,34),Vector2(14,34),Vector2(32,32),Vector2(40,26),Vector2(38,24)]
	list.append(B.turned("q_heel",k+"_12",84,138,box(41,128 if two else 136,32,24),"x",196,96,looks).merged({"pts":late[0],"cost":late[1]},true))
	list.append({"kind":"tap","img":k+"_13","area":box(86,136,64,48),"film":[k+"_wr",7],"play":1.0,"after":k+"_uhc2","pts":10 if two else 8,"cost":6 if two else 5,"hint":"Tap the box to close it"})
	var sent = {"kind":"carry","img":k+"_uhc2","spr":[k+"_pack",Vector2(48,54)],"from":at(40,133),"rows":[at(0,124).y,at(0,142).y],"hit":Rect2(-56,-50,112,100),"flick":true,
		"area":B.leave(1),"carry_hint":true,"hint":"Slide the sandwich right to the HLZ"}
	list.append(sent)
	var last = sent.merged({"img":k+"_hlz","enter":1,"height":true,"area":Rect2(464,384,500,384),"pts":4,"cost":1,"hint":"Slide the sandwich to the right"},true)
	last.erase("carry_hint")
	list.append(last)
	return list
