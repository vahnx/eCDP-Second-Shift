extends RefCounted
# Front Counter and Drive-Thru, the last two Self Study activities: serve one customer by choosing the next step from
# three cards. Same interface as lot.gd. Counts frames, 60 a second, because the original's timings are in frames.
# Seen on the supplied game: the score starts at 100, a question answered wrong first costs 5 however often it is
# missed, and running out of the 90 seconds costs 20 at the end. The customer is served to the end either way.

const WRONG = 5
const LATE = 20
const SECONDS = 90
const ARRIVE = 30 # frames before the cards appear
const RING = 60
const FADE = 40
const SLOTS = [84,254,424]
const STEP = "Choose the next step"
const READY = "Get the order ready."
const PANEL = "Order\nassembly"
const MOTTO = "Condiments first"
const TIME = "Target time: %02d:%02d"
const TOTAL = "Your total comes to XX\nyen."
const EXACT = "XX yen, that's perfect."
const ORDER = "I'd like Big Mac, medium\nfries, medium Coca-Cola."
const SORRY = "Sorry for the wait. Your\norder is ready."
const drawn = Color("db2079")
const places = preload("res://service_art.gd").at

# Cards: 0 greeting, 1 taking the order, 2 payment, 3 assembly, 4 drink, 5 sandwich, 6 fries, 7 handing over,
# 8 suggesting, 9 cleaning, 10 washing hands. A scene is its picture followed by what happens there:
# a number asks for that card, [who, line] is spoken by the crew (1) or the customer (2), a word plays that event.
const visits = {
	"counter":{"speed":10,"scenes":[
		["counter",0,[1,"Hello, welcome!\nWill you be dining in?"],[2,"Yes."],1,[1,"May I take your order?"],[2,ORDER],[1,"Will that be all for today?"],[2,"Yes."],2,[1,TOTAL],"money","pay","receipt",[1,"Please wait a moment."],3,4],
		["drinks","drink"],
		["counter","cup",5],
		["boxes","box"],
		["counter","carry_box",6],
		["frying","fries"],
		["counter","carry_fries",7,[1,SORRY],"lift",0,[1,"Thank you very much.\nEnjoy your food."]]]},
	"drive":{"speed":8,"scenes":[
		["post",0,[1,"Hello, welcome!"],1,[1,"May I take your order?"],[2,ORDER],[1,"Will that be all for today?"],[2,"Yes."],3,[1,"Please drive to the front."],4],
		["drinks","drink_away",5],
		["boxes","bag_box",6],
		["frying","bag_fries"],
		["window","bags",[1,"Hello, welcome!"],2,[1,TOTAL],"coins",[1,EXACT],"slip","read",7,[1,SORRY],"hand",0,[1,"Thank you very much.\nCome again soon."],"rest"]]}
}
# length, then [frame, picture] ("" is the empty scene), then [frame, sound], then [frame, line]
const pour = [[0,""],[5,"d1"],[65,"d2"],[125,"d3"],[165,"d4"],[205,"d5"],[245,"d6"],[270,"d7"],[285,"d8"],[290,"d9"],[345,"d10"],[615,"d11"],[645,"d12"],[715,"d13"]]
const pour_sound = [[0,97],[65,99],[125,101],[205,102],[280,100],[325,98],[345,104],[645,103]]
var events = {
	"money":[120,[[0,"money0"]]],
	"pay":[300,[[0,"money0"],[40,"money1"],[100,"money2"],[130,"money3"],[140,"slip0"],[220,"slip1"],[240,""],[260,"slip2"],[299,""]],[[60,93],[220,94]],[130,EXACT]],
	"receipt":[90,[[0,"bill0"],[28,"bill1"],[70,""]]],
	"drink":[775,pour,pour_sound],
	"drink_away":[825,pour+[[765,""]],pour_sound],
	"cup":[120,[[0,"cup0"],[60,""],[80,"cup1"]],[[80,105]]],
	"box":[195,[[0,""],[5,"b1"],[18,"b2"],[25,"b3"],[31,"b4"],[37,"b5"],[105,"b6"]]],
	"carry_box":[140,[[0,"box0"],[60,"cup1"],[80,"box1"]],[[80,106]]],
	"fries":[150,[[0,"f0"],[60,""],[90,"f2"]]],
	"carry_fries":[140,[[0,"fry0"],[60,"box1"],[80,"fry1"]]],
	"lift":[60,[[0,"lift0"],[8,"lift1"],[16,"lift2"]]],
	"bag_box":[240,[[0,"g0"],[10,"g1"],[18,"g2"],[26,"g3"],[80,""],[90,"g5"],[140,"g6"],[190,"g7"]],[[130,95]]],
	"bag_fries":[300,[[0,"h0"],[30,"h1"],[60,"h2"],[90,"h3"],[130,"h2"],[190,"h4"],[240,"h5"]],[[135,95]]],
	"bags":[120,[[0,"w0"],[40,"w1"],[90,"w2"]]],
	"coins":[130,[[0,"w3"],[100,"w2"]]],
	"slip":[170,[[0,"w4"],[60,"w5"],[120,"w2"]]],
	"read":[88,[]],
	"hand":[210,[[0,"w2"],[70,""],[90,"w7"],[160,""]]],
	"rest":[60,[]]
}

var g
var kind
var customer = "a" # the woman or the man at the counter
var scene = 0
var step = 1
var frame = 0 # since this step began
var rest = 0.0
var fade = 0 # frames left of the white change of scene
var shot = ""
var who = 0
var line = ""
var cards = []
var missed = false # a wrong card was tapped for this question
var ring = -1 # frames since the right card was tapped
var dim = -1 # the wrong card just tapped
var dimmed = 0
var left = 0
var ticks = 0

func _init(game,which):
	g = game
	kind = which

func start():
	customer = ["a","b"][randi()%2]
	g.points = 100
	left = SECONDS
	ticks = 0
	rest = 0.0
	fade = FADE/2
	scene = 0
	enter()

func now():
	return visits[kind].scenes[scene][step]

func room():
	return visits[kind].scenes[scene][0]

func enter():
	step = 1
	shot = ""
	who = 0
	line = ""
	if now() is String:
		shot = events[now()][1][0][1]
	begin()

func begin():
	frame = 0
	ring = -1
	missed = false
	dim = -1
	cards.clear()
	if now() is int:
		deal(now())
	elif now() is Array:
		speak(now()[0],now()[1])

func deal(right):
	cards = range(11).filter(func(i): return i!=right)
	cards.shuffle()
	cards.resize(2)
	cards.insert(randi()%3,right)

func speak(speaker,words):
	who = speaker
	line = words
	if fade==0:
		noise(9)

func noise(n):
	g.sound.play(0,1,n)

func asking():
	return now() is int and fade==0 and frame>=ARRIVE and ring<0

func length():
	if now() is Array:
		# Reading time goes by the English line in every language, as in the original.
		return maxi(1,now()[1].length()/2*visits[kind].speed)
	return events[now()][0]

func next():
	if step+1<visits[kind].scenes[scene].size():
		step += 1
		begin()
	elif scene+1<visits[kind].scenes.size():
		fade = FADE
	else:
		if left==0:
			g.fault(LATE)
		g.go("finish")

func tick():
	if fade>0:
		fade -= 1
		if fade==FADE/2:
			scene += 1
			enter()
		return
	if not (now() is String and now()=="rest"):
		ticks += 1
		if ticks==60:
			ticks = 0
			left = maxi(0,left-1)
	if dimmed>0:
		dimmed -= 1
	if now() is int:
		if ring>=0:
			ring += 1
			if ring>=RING:
				next()
				return
		elif frame==0:
			noise(2)
	elif now() is String:
		var event = events[now()]
		for s in event[1]:
			if s[0]==frame:
				shot = s[1]
		if event.size()>2:
			for s in event[2]:
				if s[0]==frame:
					noise(s[1])
		if event.size()>3 and event[3][0]==frame:
			speak(1,event[3][1])
	frame += 1
	if not now() is int and frame>=length():
		next()

func process(dt):
	rest += dt*60
	while rest>=1 and g.state==kind:
		rest -= 1
		tick()

func right_key():
	pass

func slot(p):
	for i in 3:
		if Rect2(SLOTS[i]-64,632,128,128).has_point(p):
			return i
	return -1

func press(p):
	var i = slot(p)
	if i<0 or not asking():
		return
	if cards[i]==now():
		noise(8)
		ring = 0
		if missed:
			g.fault(WRONG)
	else:
		noise(3)
		missed = true
		dim = i
		dimmed = 20

func move(_p):
	pass

func release(_p):
	pass

# --- drawing -------------------------------------------------------------------------------------------------

func put(name):
	g.draw_texture(g.picture("v_"+name),places[name])

func words(s,cx,y,w):
	# One size for all lines, the block in the middle and its lines starting together.
	if not g.lang in g.drawn:
		if g.testing and not g.strings.has(s):
			g.problems[g.lang+" missing: "+s] = true
		var found = g.fit(g.translated(s),w,2,30,22,14,g.pixel)
		g.write(found,cx-w/2.0,y-(found.lines.size()-1)*found.gap/2,w,"c",g.pixel,Color.BLACK)
		return
	var size = 22
	var lines = g.translated(s).split("\n")
	while size>13 and widest(lines,size)>w:
		size -= 1
	if g.testing and size<18:
		g.problems[g.lang+" too small: "+s] = true
	g.block(s,cx-minf(widest(lines,size),w)/2,y-(lines.size()-1)*15,size,w,30)

func widest(lines,size):
	var most = 0.0
	for one in lines:
		most = maxf(most,g.pixel.get_string_size(one,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
	return most

func shaded(s,y,x,w,size=22):
	for d in [Vector2(2,2),Vector2(2,0),Vector2(0,2),Vector2.ZERO]:
		g.text_line(s,y+d.y,size,Color.WHITE if d==Vector2.ZERO else Color("a00050"),x+d.x,w,g.pixel)

func draw():
	var talk = not room() in ["drinks","boxes","frying"]
	if talk:
		g.draw_texture(g.picture("v_talk"),Vector2.ZERO)
		if kind=="drive":
			put("driver")
		elif customer=="b":
			put("man")
		shaded("You",154,12,88)
		shaded("Customer",154,410,98)
		if who>0:
			put("left" if who==1 else "right")
			words(line,180 if who==1 else 344,64,300)
	else:
		g.draw_texture(g.picture("v_order"),Vector2.ZERO)
		if kind=="drive":
			put("three")
		words(READY,136,62,226)
		g.block(PANEL,338,42,22,150,26,2)
		g.text_line(MOTTO,252,20,Color.BLACK,282,220,g.pixel)
	g.text_line(g.filled(TIME,[left/60,left%60]),362 if talk else 354,22,Color("ff92fb"),130,290,g.pixel)
	var counter = room()=="counter"
	g.draw_texture(g.picture("v_"+room()+("_"+customer if counter else "")),Vector2(0,384))
	if shot!="":
		put(shot+("_"+customer if counter else ""))
	if now() is int and fade==0 and g.state==kind:
		questions()
	if fade>0:
		var white = clampf(1.0-(absf(fade-FADE/2.0)-4)/(FADE/2.0-4),0,1)
		g.draw_rect(Rect2(0,0,512,768),Color(1,1,1,white))

func questions():
	if ring>=0:
		var i = cards.find(now())
		card(i,Color("ffc4dc"),Vector2(2,2))
		g.draw_texture(g.picture("l_ring"),Vector2(SLOTS[i]-79,465))
		return
	shaded(STEP,412,0,512)
	if frame>=ARRIVE:
		for i in 3:
			card(i,Color(0.62,0.62,0.68) if i==dim and dimmed>0 else Color.WHITE)

func card(i,tint,off=Vector2.ZERO):
	g.paint("v_card%d" % cards[i],Vector2(SLOTS[i],0)+places.card+off,tint)
