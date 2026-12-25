extends RefCounted
# Lot & Lobby, fourth Self Study activity: find the 18 places to clean in three connected areas.
# Same interface as hash.gd and egg.gd. Also holds the SOC Guide chapter opened by the pink book.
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
# SOC Guide, chapter 1: heading, text, then the pink Advice pages.
const CHAPTER = "①Cleaning Store"
const book = [
	["Courtesy to Customers","■Try your best to find what\nthe customer needs.",[
		"■If a customer forgets their\nnapkin, bring them one.\n■Hold the door open for the\ncustomers.",
		"■Spilled drinks are replaced for\nfree.\n■If a customer is unsatisfied,\nreplace the order and apologise.\n■If a customer has a lot of food,\nhelp them carry it."]],
	["Courtesy to Customers","■The prices of the food are\ncreated with consideration\nfor the customer.",[]],
	["Cleaning the Store","■For details on the\ncleaning tools,\nrefer to the \"C&S\nGuide\".",[]],
	["Cleaning the Store","■Check the trash can in the\ntray bin and compress or\nempty it if needed.",[
		"■The tray bin is checked every\n30m. Check it every 15m during\npeak time.\n■Wipe off any spilled food or\ndrink off of the top and the\ndoor of the tray bin.",
		"■Clean up food and drink spills\non the tray bin.\n■Compress the trash in the tray\nbin when necessary.\n■Replace the pack liner before\nit overflows.",
		"■Make sure the pack liner is\ninvisible from the tray bin.\n■Change the tray bins every\nday and wipe with clean,\nsterile washcloths."]],
	["Cleaning the Store","■When you mop the floor, put\nthe wet floor sign out to let\ncustomers know to be careful.",[
		"■Sweep before mopping. Don't\nleave any corners unchecked\nor anything unswept.\n■Clean partially during peak time\nand stay 1.5m/5ft away from the\ncustomers while doing so.",
		"■Fill a clean mop bucket with\nthe McDonald's floor cleaner\nand hot water.\n■Mop the floors 15m before\npeak time to allow the floors\nto dry first.",
		"■Mop each section. Clean each\n3m x 3m/10ft x 10ft section\nin a figure-eight pattern.\n■Place the \"wet-floor\" signs\naround mopped areas until\nthey are fully dry.",
		"■Use separate mops for the\nlobby and the kitchen. This\nprevents grease from the\ngrilling area from getting\ninto the lobby."]],
	["Cleaning the Store","■Stock up the napkins and the\nashtrays.",[
		"■Stock the ashtrays.\n■Refill the napkin dispenser.",
		"■Return newspapers left in the\nseating area to where they\nbelong. Make sure it is up-to-\ndate."]],
	["Cleaning the Store","■Clean up the seats.",[
		"■Clear all trays and remove any\ntrash from the tables.\n■Return used trays to the counter\nand wipe with the (pink) counter\ncloth. Wash, rinse and sanitise\nin the sink once a day.",
		"■Use a clean, pink counter cloth\nto wipe the tables and the trays\nof the high chairs.\n■Remove dust and grease from\nphotos, dividers and other\nupholstery.",
		"■Use a clean, green counter\ncloth to wipe the seats of\nthe upholstery and chairs.\n■Always use a clean counter\ncloth. Get a new one if you\nneed to.",
		"■If there is a smoking area,\nclean up any ashes around it.\nMake sure that there is water\ninside too."]],
	["Cleaning Windows & Doors","■For details on\ncleaning the doors\nand windows, refer\nto the \"C&S Guide\".",[]]
]

var g
var area = "lobby"
var done = {}
var fresh = true
var spot = -1 # place being explained
var clock = 0.0
var quiet = 0.0
var hinted = false
var leaving = -1.0 # FINISH! before the SOC Guide opens
var leaf = 0
var tip = -1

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
		g.sound.play(0,1,0)
		leaving = 0.0
	elif area=="lobby" and WC.has_point(p):
		enter("wc")
	elif EXIT.has_point(p):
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
			g.sound.play(0,1,0)
		elif i<0 and not complete(area):
			hinted = true

func process(dt):
	if leaving>=0:
		leaving += dt
		if leaving>=3:
			leaf = 0
			tip = -1
			g.go("guide")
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

# --- SOC Guide ---------------------------------------------------------------------------------------------

func turn(by):
	if tip>=0:
		tip = clampi(tip+by,0,book[leaf][2].size()-1)
	else:
		leaf = clampi(leaf+by,0,book.size()-1)
	g.sound.play(0,1,0)

func guide_back():
	if tip>=0:
		tip = -1
	else:
		g.crew.best("soc",1,1)
		g.save_records()
		if g.from_chart:
			g.go("chart")
			return
		g.page = g.reviews.lot.size()-1
		g.go("review")

func guide_release(p):
	if p.x<76 and p.y>687:
		guide_back()
	elif Rect2(32,402,200,200).has_point(p):
		turn(-1)
	elif Rect2(276,402,200,200).has_point(p):
		turn(1)
	elif tip<0 and book[leaf][2].size()>0 and Rect2(404,656,108,112).has_point(p):
		tip = 0
		g.sound.play(0,1,0)
	g.queue_redraw()

func guide_draw():
	var now = book[leaf]
	var tips = now[2].size()
	var photo = tip<0 and leaf in [2,7]
	g.draw_texture(g.picture("l_tip" if tip>=0 else ("l_pagepic" if photo else "l_page")),Vector2.ZERO)
	g.text_line(CHAPTER,48,24,Color("fb92c3"),62,392,g.pixel)
	if tip>=0:
		g.block(now[2][tip],38,120,24,440,40)
		for i in tips:
			var at = Vector2(482-20*(tips-i),88)
			g.draw_circle(at,8,Color("51413c"))
			g.draw_circle(at,6,g.pink if i==tip else Color.WHITE)
	else:
		g.block(now[0],38,120,24,430,40,1)
		g.block(now[1],38,160,24,244 if photo else 440,40,5)
		if tips>0:
			g.draw_texture(g.picture("l_mark"),Vector2.ZERO)
			g.part("l_advice",0,0,102,108,Vector2(410,660))
			g.draw_rect(Rect2(422,674,78,19),Color("fbbae3"))
			g.text_line("Advice",690,18,Color("cb0061"),418,86)
	if leaf==book.size()-1:
		g.text_line("- END -",350,22,Color.BLACK,30,130,g.pixel)
	g.text_line(g.filled("page.%02d/%02d",[leaf+1,book.size()]),358,22,Color("cb0061"),330,140,g.pixel)
	var first = (tip if tip>=0 else leaf)==0
	var last = (tip if tip>=0 else leaf)==(tips if tip>=0 else book.size())-1
	if first:
		g.draw_texture(g.picture("l_noprev"),Vector2(28,398))
	if last:
		g.draw_texture(g.picture("l_nonext"),Vector2(272,398))
	g.text_line("Prev Page",455,30,Color("5b5b5b") if first else g.pink,36,190)
	g.text_line("Next Page",455,30,Color("5b5b5b") if last else g.pink,280,190)
	g.text_line("Back",757,18,Color("717171"),8,60)
