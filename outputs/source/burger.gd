extends "res://act.gd"
# The four burgers made at the prep table: Cheeseburger (c), Big Mac (g), Teriyaki McBurger (y) and Filet-O-Fish (o).
# The fields are explained in act.gd. Order, areas, points and hint costs are from ecdp-rust (see RUST-REFERENCE.md).
# The supplied game has the kitchen the other way round (cart on the left), so its own second set of places is used;
# the points of all four were seen on it.

const BUN = Rect2(-32,-24,64,48) # where a bun, a slice or a leaf can be picked up around its middle
const TONGS = Rect2(-30,-32,60,64)
const TURN = "Turn the other bun over onto the sandwich"
const RIGHT = "Tap the right edge or press Right"
const LEFT = "Tap the left edge or press Left"

static func leave(side):
	# The strip along the edge that moves on to the next station; beyond the edge counts too.
	return Rect2(-200,384,232,384) if side<0 else Rect2(480,384,232,384)

static func table(k):
	var list = buns(k)
	list.append_array({"c":cheese,"g":big,"y":teriyaki,"o":fish}[k].call())
	return list+wrapping(k)

static func buns(k):
	# From the bread cart to the prep table. The sheet or box is fetched while the buns are heated.
	var y = {"c":43,"g":149,"y":93,"o":43}[k]
	var bun = [k+"_bun",{"g":Vector2(40,30)}.get(k,Vector2(38,30))]
	var bun2 = [k+"_bun2",bun[1]]
	var list = [
		{"kind":"take","img":"u_rack","area":box(203,y,40,24),"keep":true,"pts":5,"cost":1,"hint":"Take the buns from the bread cart"},
		{"kind":"carry","img":"u_rack","spr":bun,"from":at(203,y),"hit":BUN,"area":leave(1),"carry_hint":true,"hint":"Carry the buns right to the toaster"}
	]
	var wait = {"kind":"wait","img":"u_toast","enter":-1,"time":4.1}
	var out = {"kind":"carry","img":k+"_out","out":"u_toast","rest":false,"from":at(107,91),"area":leave(1),"pts":5,"cost":3,"hint":"Take the toasted buns to the prep table"}
	if k=="o":
		list.append_array([
			{"kind":"carry","img":"u_toast","enter":1,"spr":bun,"from":at(40,43),"height":true,"hit":BUN,"area":box(150,144,96,96),
				"keep":true,"carry_hint":true,"pts":5,"hint":"Put the buns into the steamer"},
			{"kind":"carry","img":"o_open","spr":bun,"from":at(150,110),"hit":BUN,"near":Rect2(-200,-200,400,400),"area":box(150,144,123,14),"pts":5,"cost":2,"hint":"Put the buns into the steamer"},
			{"kind":"tap","img":"o_in","area":box(126,181,30,20),"pts":5,"cost":3,"hint":"Tap the handle to close the steamer"},
			{"kind":"tap","img":"u_toast","area":box(80,179,30,20),"mark":true,"pts":5,"cost":3,"hint":"Tap the red button"}
		])
		wait.merge({"img":"o_lit","time":3.0},true)
		out.merge({"img":"o_out","out":"o_open","from":at(150,144),"pts":6,"cost":5,"hint":"Take the steamed buns to the prep table"},true)
	else:
		list.append({"kind":"carry","img":"u_toast","enter":1,"spr":bun,"from":at(40,y),"height":true,"hit":BUN,"area":box(104,7,123,14),"mark":true,
			"film":[("g" if k=="g" else "c")+"_in",3],"play":0.5,"pts":5,"cost":3,"hint":"Put the buns into the toaster"})
	list.append_array([
		{"kind":"tap","img":"o_go1" if k=="o" else "u_go1","area":leave(1),"side":1,"hint":RIGHT},
		{"kind":"tap","img":"u_prep","enter":1,"area":{"c":box(67,186,110,12),"g":box(93,12,52,24),"y":box(194,170,118,12),"o":box(189,186,110,12)}[k],
			"pts":5,"cost":3,"hint":"Take a box from the shelf above" if k=="g" else "Take a wrapping sheet from below"},
		{"kind":"tap","img":k+"_go2","area":leave(-1),"side":-1,"hint":LEFT},
		wait
	])
	if k=="o":
		list.append({"kind":"tap","img":"u_toast","area":box(126,141,30,20),"pts":6,"cost":5,"hint":"Tap the handle to open the steamer"})
	out.merge({"spr":bun2,"hit":BUN})
	list.append(out)
	list.append({"kind":"carry","img":k+"_prep","enter":1,"spr":bun2,"from":at(40,91),"height":true,"hit":BUN,
		"area":{"c":box(74,122,64,24),"g":box(128,140,48,24),"y":box(232,123,64,24),"o":box(182,122,64,24)}[k],
		"pts":5,"cost":3,"hint":"Lay the buns in the box" if k=="g" else "Lay the buns on the wrapping sheet"})
	return list

static func piece(img,spr,from,pick,area,hint,cost=3):
	# Something light from one of the boxes at the back of the prep table.
	return {"kind":"carry","img":img,"spr":spr,"rest":false,"from":from,"pick":pick,"hit":BUN,"area":area,"pts":5,"cost":cost,"hint":hint}

static func squeeze(img,k,from,goal,pts):
	# The sauce bottle. It stays at the bun for a moment.
	var look = [k+"_sauce",{"g":Vector2(34,106),"y":Vector2(34,98),"o":Vector2(36,96)}[k]]
	return {"kind":"carry","img":img,"out":img+"o","after":img+"o","spr":look,"rest":false,"from":from,"pick":Rect2(from-Vector2(30,46),Vector2(60,92)),
		"hit":Rect2(-64,-64,128,128),"area":box(goal.x,goal.y,48,64),"left":at(goal.x,goal.y),"play":0.4,"pts":pts,"cost":5 if k=="g" else 3,"hint":"Squeeze the sauce onto the bun"}

static func gun(img,spr,x,hint):
	return {"kind":"carry","img":img,"out":img+"o","after":img+"o","spr":[spr,Vector2(106,130)],"rest":false,"from":at(x,62),"pick":box(x,62,35,43),"hit":Rect2(-70,-86,140,172),
		"area":box(86,96,30,8),"left":at(86,96),"play":0.4,"pts":5,"cost":3,"hint":hint}

static func shake(img,film,from,goal):
	return {"kind":"carry","img":img,"out":img+"o","after":img+"o","spr":["u_shake",Vector2(10,92)],"rest":false,"from":at(154,82),"pick":box(154,82,34,40),"hit":Rect2(-30,-16,60,32),
		"area":box(goal.x,goal.y,30,16),"film":[film,5],"play":0.8,"cost":5,"hint":"Sprinkle the onions on the bun"}.merged(from,true)

static func along(img,spr,x,y,area,more):
	# The sheet or box slides along the table, held at its right side.
	var s = {"kind":"carry","img":img,"spr":spr,"from":at(x,y),"rows":[at(0,y).y,at(0,y).y],"grab":true,"hit":Rect2(64,-80,64,160),"span":136,
		"area":area,"pts":5,"cost":2,"hint":"Slide the sandwich right to the UHC"}
	s.merge(more,true)
	return s

static func middle(x):
	return Rect2(x*2,384,900,384) # far enough to the right

static func tray(first,x,y,label,pts,cost):
	return {"kind":"tap","img":first,"area":box(x+1,y-2,41,17),"pts":pts,"cost":cost,"hint":"Tap the "+label+" tray to open it"}

static func tongs(img,look,x,y,pts,cost):
	# The tongs reach into the tray, and draw back a little with the meat.
	return {"kind":"carry","img":img,"out":img+"o","after":img+"o","spr":["u_tongs",Vector2(26,98)],"rest":false,"from":at(201,35),"pick":box(201,35,30,20),"hit":TONGS,
		"area":box(x,y,41,17),"glider":[look[0],look[1],at(x,y),at(x+24,y)],"play":0.15,"pts":pts,"cost":cost,"hint":"Take the meat with the tongs"}

static func shut(img,look,x,y,pts,cost):
	return {"kind":"tap","img":img,"still":[look[0],at(x+24,y)-look[1]],"safe":box(x+24,y,30,32),"area":box(x-3,y-32,41,17),"pts":pts,"cost":cost,"hint":"Tap the tray to close it"}

static func turned(k,img,x,y,goal,axis,start,end,looks):
	var pictures = []
	for i in looks.size():
		pictures.append([k+str(i),looks[i]])
	return {"kind":"carry","img":img,"out":img+"o","spr":pictures[0],"turn":[axis,start,end,pictures],"rest":false,"from":at(x,y),"hit":BUN,"area":goal,"pts":6,"cost":5,"hint":TURN}

const HEEL = [Vector2(52,32),Vector2(42,36),Vector2(26,38),Vector2(16,38),Vector2(32,32)]

static func cheese():
	var meat = ["u_meat",Vector2(26,110)]
	var onions = shake("c_4","c_on",{},Vector2(156,112))
	onions.pts = 5
	return [
		gun("c_1","u_must",23,"Put mustard on the bun"),
		gun("c_2","u_ketch",65,"Put ketchup on the bun"),
		along("u_prep",["c_box0",Vector2(134,48)],74,120,middle(184),{"hint":"Slide the sheet to the right"}),
		onions,
		piece("c_5",["u_pick",Vector2(14,12)],at(154,43),box(154,43,34,20),box(180,124,30,24),"Put the pickles on the bun"),
		piece("c_6",["u_chee",Vector2(32,16)],at(195,74),box(195,74,34,25),box(180,126,50,50),"Lay a cheese slice on the bun"),
		along("u_prep",["c_box1",Vector2(134,48)],184,120,leave(1),{"finger":true}),
		tray("c_7",82,45,"10:1",5,3).merged({"enter":1}),
		tongs("c_8",meat,86,93,5,3),
		shut("c_8o",meat,86,93,6,3),
		{"kind":"carry","img":"c_9o","spr":meat,"from":at(110,93),"hit":TONGS,"area":box(74,190,24,24),"pts":6,"cost":5,"hint":"Lay the patty on the bun"},
		turned("c_heel","c_11",124,144,box(74,132,32,24),"x",252,152,HEEL)
	]

static func big():
	var pair = ["g_meat",Vector2(26,118)]
	var first = squeeze("g_1","g",at(146,14),Vector2(109,66),0)
	first.merge({"keep":true,"carry_hint":true,"cost":0},true)
	var second = squeeze("g_2","g",at(109,66),Vector2(157,70),6)
	second.merge({"rest":second.spr,"pick":Rect2(at(109,66)-Vector2(64,64),Vector2(128,128)),"near":Rect2(-192,-192,384,384),"img":"g_2o"},true)
	var one = shake("g_3","g_on",{},Vector2(78,112))
	one.merge({"keep":true,"carry_hint":true,"cost":0,"after":"g_4o"},true)
	var two = shake("g_4o","g_om",{"from":at(78,85),"out":"g_4o","after":"g_4o"},Vector2(126,112))
	two.merge({"rest":two.spr,"pick":box(78,85,30,16),"near":Rect2(-90,-48,180,96),"pts":6},true)
	return [
		first, second, one, two,
		along("u_prep",["g_box0",Vector2(96,44)],128,132,middle(200),{"hit":Rect2(8,-48,96,96),"span":112,"hint":"Slide the box to the right"}),
		piece("g_6",["u_lett",Vector2(32,30)],at(235,73),box(235,73,34,25),box(200,134,64,24),"Put lettuce on the bun"),
		piece("g_7",["u_pick",Vector2(14,12)],at(154,43),box(154,43,34,20),box(180,128,30,24),"Put the pickles on the bun"),
		piece("g_8",["u_chee",Vector2(32,16)],at(195,74),box(195,74,34,25),box(222,134,50,50),"Lay a cheese slice on the bun"),
		along("u_prep",["g_box1",Vector2(96,44)],200,132,leave(1),{"hit":Rect2(8,-48,96,96),"span":112,"finger":true}),
		tray("g_9",82,45,"10:1",5,3).merged({"enter":1}),
		tongs("g_10",pair,86,93,5,3),
		shut("g_10o",pair,86,93,5,2),
		{"kind":"carry","img":"g_11o","spr":pair,"from":at(110,93),"hit":TONGS,"area":box(89,190,24,24),"keep":true,"carry_hint":true,"hint":"Lay the patty on the bun"},
		{"kind":"carry","img":"g_12o","spr":["u_meat",Vector2(26,110)],"from":at(89,190),"hit":TONGS,"near":Rect2(-90,-96,180,192),"area":box(42,182,24,24),"pts":6,"cost":5,"hint":"Lay the patty on the bun"},
		{"kind":"carry","img":"g_13","out":"g_13o","spr":["g_club",Vector2(46,24)],"rest":false,"from":at(46,128),"hit":BUN,"area":box(90,128,32,24),"carry_hint":true,"hint":"Put the middle layer on the bottom bun"},
		turned("g_crown","g_14",41,134,box(86,126,32,24),"x",90,190,[Vector2(38,28),Vector2(32,34),Vector2(20,38),Vector2(26,36),Vector2(36,34)])
	]

static func teriyaki():
	var meat = ["y_meat",Vector2(36,108)]
	var dark = ["y_meat2",Vector2(66,108)]
	return [
		squeeze("y_1","y",at(186,14),Vector2(226,74),5),
		piece("y_2",["u_lett",Vector2(32,30)],at(235,73),box(235,73,34,25),box(228,138,30,24),"Put lettuce on the bun"),
		along("u_prep",["y_box1",Vector2(112,60)],204,128,leave(1),{"hit":Rect2(12,-80,64,160),"span":104,"finger":true,"pts":6,"cost":3}),
		tray("y_5",127,45,"TERI",6,4).merged({"enter":1}),
		tongs("y_6",meat,131,93,6,4),
		shut("y_6o",meat,131,93,6,3),
		{"kind":"carry","img":"y_7o","spr":meat,"from":at(155,93),"hit":TONGS,"area":box(192,131,32,39),"after":"y_8","play":0.15,"pts":6,"cost":5,"hint":"Dip the patty into the teriyaki sauce"},
		{"kind":"carry","img":"y_8","out":"y_8o","spr":["y_tongs",Vector2(20,98)],"rest":false,"from":at(240,35),"pick":box(240,35,30,20),"hit":TONGS,"area":box(191,127,32,39),
			"keep":true,"pts":6,"cost":5,"hint":"Lift the patty out with the other tongs"},
		{"kind":"carry","img":"y_9o","spr":["y_drag",Vector2(36,112)],"from":at(192,127),"rows":[638,638],"hit":TONGS,"near":Rect2(-48,-60,96,120),"area":Rect2(-200,384,554,384),"show":at(173,127),
			"film":["y_shake",5],"play":0.55,"keep":true,"pts":6,"cost":5,"hint":"Pull the patty left to let the sauce drip off"},
		{"kind":"carry","img":"y_9o","spr":dark,"from":at(173,127),"hit":TONGS,"area":box(102,190,24,24),"pts":6,"cost":5,"hint":"Lay the patty on the bun"},
		turned("y_heel","y_10",98,126,box(98,142,32,24),"y",604,664,[Vector2(38,32),Vector2(38,40),Vector2(38,36),Vector2(38,24),Vector2(38,6),Vector2(38,18)])
	]

static func fish():
	var meat = ["o_fish",Vector2(34,84)]
	var take = tongs("o_6",meat,131,119,5,3)
	take.merge({"spr":["o_tongs",Vector2(36,86)],"from":at(162,140),"pick":box(162,140,30,14),"hint":"Take the fish portion with the tongs"},true)
	return [
		squeeze("o_1","o",at(226,14),Vector2(176,62),5),
		piece("o_2",["o_chee",Vector2(16,16)],at(195,74),box(195,74,34,25),box(226,126,50,50),"Lay a cheese slice on the bun"),
		along("u_prep",["o_box1",Vector2(134,48)],182,120,leave(1),{"finger":true,"pts":3,"cost":1}),
		along("o_uhc",["o_box2",Vector2(134,48)],74,136,leave(1),{"enter":1,"finger":true,"pts":3,"cost":1,"hint":"Slide the sandwich right to the HLZ"}),
		tray("o_5",127,71,"FISH",4,1).merged({"enter":1}),
		take,
		shut("o_6o",meat,131,119,5,2),
		{"kind":"carry","img":"o_7o","spr":meat,"from":at(155,119),"hit":TONGS,"area":box(74,180,24,24),"pts":6,"cost":5,"hint":"Lay the fish portion on the bun"},
		turned("o_heel","o_8",124,144,box(74,132,32,24),"x",252,152,HEEL)
	]

static func wrapping(k):
	var y = 133 if k=="g" else 138
	var look = [k+"_pack",{"g":Vector2(46,52),"y":Vector2(36,34)}.get(k,Vector2(38,34))]
	var empty = "o_hlz" if k=="o" else k+"_uhc2"
	var sent = {"kind":"carry","img":k+"_hlz","spr":look,"rows":[at(0,124).y,at(0,142).y],"hit":Rect2(-56,-50,112,100) if k=="g" else Rect2(-56,-42,112,84),"flick":true,"hint":"Slide the sandwich to the right"}
	var list = [{"kind":"tap","img":{"c":"c_12","g":"g_15","y":"y_11","o":"o_9"}[k],"area":box(42,132,64,48) if k=="g" else box(70,132,96,64),"film":[k+"_wr",6 if k=="g" else 12],"play":0.9 if k=="g" else 1.8,"after":empty,
		"pts":6,"cost":{"c":4,"g":5,"y":2,"o":4}[k],"hint":"Tap the box to close it" if k=="g" else "Tap the sandwich to wrap it"}]
	if k=="o":
		list.append(sent.merged({"from":at(70,y),"area":Rect2(464,384,500,384),"pts":5,"cost":2}))
	else:
		list.append(sent.merged({"img":empty,"from":at(86 if k=="g" else 70,y),"area":leave(1),"pts":6 if k=="c" else 5,"cost":3 if k=="c" else 2,"hint":"Slide the sandwich right to the HLZ"},true))
		list.append(sent.merged({"enter":1,"from":at(40,y),"height":true,"area":Rect2(464,384,500,384)}))
	return list
