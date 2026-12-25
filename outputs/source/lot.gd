extends RefCounted
# Lot & Lobby, fourth Self Study activity: find the 18 places to clean in three connected areas.
# Same interface as hash.gd and egg.gd.
# Measured on the supplied game: the score starts at 100. Five idle seconds or a tap on nothing shows a hint,
# and the next place tapped then costs 3, even one that is already clean. Finished areas cost nothing.
# Opening the SOC Guide ends the training without a score.

const COST = 3
const RING_TIME = 0.75
const READ_TIME = 7.95 # the original keeps the explanation up this long and it cannot be skipped
const WC = Rect2(14,402,80,80)
const EXIT = Rect2(420,402,80,80)
const BOOK = Rect2(388,624,124,144)
const FIRST = "Tap areas you\nshould clean.\nYou will learn\nwhat to do there."
const ANOTHER = "Please select\nanother location."
const AREA_DONE = "How clean &\npretty!\n\nLet's go to\nanother area."
const ALL_DONE = "You cleaned\neverything.\nThank you!"
const READ = "Read the upper screen."
# say: where the pointer bubble goes. right: its tail is on the right.
const areas = {
	"lobby":[
		{"hit":[Rect2(262,440,80,122)],"mid":Vector2(275,497),"say":Vector2(0,0),"right":true,"text":"Entrance Door\n\nBe sure that\nthis area is clean."},
		{"hit":[Rect2(334,512,52,56)],"say":Vector2(66,14),"right":true,"text":"Baby Chair\n\nWipe the seat and\ntable with a clean\ncounter cloth."},
		{"hit":[Rect2(106,446,50,68)],"say":Vector2(36,0),"text":"Wet Floor Sign\n\nClean dirty floors\nwith a mop.\nPut out the\nwet floor sign."},
		{"hit":[Rect2(120,512,78,90)],"say":Vector2(94,38),"text":"Tray Bin\n\nCheck the tray bins\nand replace the\ntrash bags if you\nneed to."},
		{"hit":[Rect2(168,578,82,70),Rect2(256,556,82,68),Rect2(344,546,78,58),Rect2(384,570,120,110),Rect2(200,630,82,64),Rect2(284,608,84,64),Rect2(328,642,78,62),Rect2(236,664,82,60)],"mid":Vector2(330,626),"say":Vector2(38,104),"right":true,"text":"Table\n\nIf customers left\ntrays out, pick\nthem up and\nwipe the table."},
		{"hit":[Rect2(130,650,72,84)],"say":Vector2(96,164),"text":"The Floors\n\nPick up trash you\nsee and sweep up\ndust with a broom."}],
	"wc":[
		{"hit":[Rect2(26,550,78,122)],"say":Vector2(2,66),"text":"Trash Can\n\nCheck the trash\nbag and replace\nif needed."},
		{"hit":[Rect2(74,392,72,122),Rect2(64,492,136,84)],"mid":Vector2(130,526),"say":Vector2(48,0),"text":"Mirror & Sink\n\nWipe up dirt and\nwater splashes.\nRefill the soap."},
		{"hit":[Rect2(310,580,42,44)],"say":Vector2(46,90),"right":true,"text":"Toilet Paper\n\nCheck the toilet\npaper and refill\nif needed."},
		{"hit":[Rect2(154,634,68,100)],"say":Vector2(108,152),"text":"Wet Floor Sign\n\nPut out the wet\nfloor sign when\nmopping."},
		{"hit":[Rect2(340,560,52,122)],"say":Vector2(80,112),"right":true,"text":"Toilet Bowl\n\nSpray restroom\ncleaner, scrub with\nbrush and rinse."},
		{"hit":[Rect2(256,482,50,98)],"say":Vector2(0,10),"right":true,"text":"Urinal\n\nWear gloves to\nclean the toilet\nbowl."}],
	"out":[
		{"hit":[Rect2(308,580,68,84)],"say":Vector2(30,116),"right":true,"text":"Entrance Door\n\nBe sure that\nthis area is clean."},
		{"hit":[Rect2(380,568,48,60)],"say":Vector2(110,78),"right":true,"text":"Tray Bin\n\nCheck the tray bins\nand replace the\ntrash bags if you\nneed to."},
		{"hit":[Rect2(100,570,44,34),Rect2(144,583,44,32),Rect2(188,598,58,46)],"mid":Vector2(177,606),"say":Vector2(98,86),"text":"Windows\n\nSpray McDonald's\ncleaner (12 times\ndiluted) & clean."},
		{"hit":[Rect2(0,384,164,160)],"mid":Vector2(80,470),"say":Vector2(0,0),"text":"Dumpster\n\nCarry trash to the\ndumpster. Don't\ndrag the bag!"},
		{"hit":[Rect2(170,662,150,36)],"say":Vector2(142,158),"text":"Ledges\n\nMop the ledges\nregularly."},
		{"hit":[Rect2(110,698,250,70)],"mid":Vector2(166,706),"say":Vector2(84,178),"text":"Car Park\n\nSweep up dirt\nwith a broom."}]
}
var g
var area = "lobby"
var done = {}
var fresh = true
var spot = -1 # place being explained
var clock = 0.0
var quiet = 0.0
var hinted = false
var leaving = -1.0 # FINISH! before the SOC Guide opens

func _init(game):
	g = game

func start():
	area = "lobby"
	done = {"lobby":[],"wc":[],"out":[]}
	fresh = true
	spot = -1
	clock = 0.0
	leaving = -1.0
	calm()
	g.points = 100

func calm():
	quiet = 0.0
	hinted = false

func complete(a):
	return done[a].size()==areas[a].size()

func enter(a):
	# A hint that is already showing stays due in the next area.
	area = a
	fresh = false
	quiet = 0.0
	if complete(a):
		hinted = false

func right_key():
	pass

func press(_p):
	pass

func move(_p):
	pass

func find(p):
	for i in areas[area].size():
		for r in areas[area][i].hit:
			if r.has_point(p):
				return i
	return -1

func release(p):
	if spot>=0 or leaving>=0 or p.y<384:
		return
	if BOOK.has_point(p):
		g.bell(g.noises.FINISH)
		leaving = 0.0
	elif area=="lobby" and WC.has_point(p):
		g.sound.play(0,1,2)
		enter("wc")
	elif EXIT.has_point(p):
		g.sound.play(0,1,2)
		enter("out" if area=="lobby" else "lobby")
	else:
		var i = find(p)
		if i>=0 and hinted:
			g.fault(COST)
			calm()
		if i>=0 and not done[area].has(i):
			spot = i
			clock = 0.0
			calm()
			g.sound.play(0,1,8)
		elif i<0 and not complete(area):
			g.sound.play(0,1,3)
			hinted = true

func process(dt):
	if leaving>=0:
		leaving += dt
		if leaving>=3:
			# The book opens on what this room is about, and closes to START.
			g.page = g.reviews.lot.size()-1
			g.go("guide")
			g.soc.open(1,{"lobby":1,"wc":2,"out":3}[area],"review")
	elif spot>=0:
		clock += dt
		if clock>=READ_TIME:
			done[area].append(spot)
			spot = -1
			fresh = false
			calm()
			if complete("lobby") and complete("wc") and complete("out"):
				g.go("finish")
	else:
		quiet += dt
		if quiet>g.HINT_AFTER and not complete(area):
			hinted = true

func center(i):
	var s = areas[area][i]
	return s.get("mid",s.hit[0].get_center())

func suggestion():
	# The next place to clean, or the way to an area that still needs it.
	for i in areas[area].size():
		if not done[area].has(i):
			return center(i)
	if area=="lobby" and not complete("wc"):
		return Vector2(53,441)
	return Vector2(461,441)

func bubble():
	if complete("lobby") and complete("wc") and complete("out"):
		return ALL_DONE
	if complete(area):
		return AREA_DONE
	return FIRST if fresh else ANOTHER

func draw():
	var reading = spot>=0 and clock>=RING_TIME
	g.draw_texture(g.picture("l_top1" if reading else "l_top0"),Vector2.ZERO)
	if reading:
		g.block(areas[area][spot].text,288,97,20,204,30)
	else:
		g.block(bubble(),288,108,20,204,30)
	g.text_line(g.filled("6 locations / %d clean",done[area].size()),359,22,Color("fba2cb"),0,512,g.pixel)
	g.draw_texture(g.picture("l_"+area),Vector2(0,384))
	if spot>=0:
		if reading:
			var s = areas[area][spot]
			var at = s.say+Vector2(0,384)
			g.draw_texture(g.picture("l_say1" if s.get("right",false) else "l_say0"),at)
			g.text_line(READ,at.y+48,22,Color.BLACK,at.x+22,326,g.pixel)
		else:
			g.draw_texture(g.picture("l_ring"),center(spot)-Vector2(79,79))
		return
	if area=="lobby":
		icon("l_bwc","WC",Vector2(20,408))
		icon("l_bout","OUT",Vector2(428,408))
	else:
		icon("l_bin","IN",Vector2(428,408))
	g.draw_texture(g.picture("l_soc"),Vector2(390,626))
	if g.lang!="en":
		g.draw_rect(Rect2(397,632,106,18),Color("fbbae3"))
		g.text_line("SOC Guide",648,17,Color("cb0061"),394,112)
	if leaving>=0:
		g.finish_word(leaving)
	elif g.state=="lot" and (hinted or quiet>g.HINT_AFTER):
		g.pulse(suggestion())

func icon(key,word,at):
	g.draw_texture(g.picture(key),at)
	g.text_line(word,at.y+60,17,Color("5b5b5b"),at.x+2,62)
